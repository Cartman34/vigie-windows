// @author Florent HAZARD <f.hazard@sowapps.com>
import { doAction } from './actions.js';
import { API, TOKEN } from './api.js';
import { HDS } from './dialog.js';
import { esc } from './format.js';
import { toast } from './refresh.js';

// THE PAGE'S OWN CACHE, AND IT LIVES ONLY AS LONG AS THE WINDOW IS OPEN. It spares a second request while the
// user folds and unfolds the same branch, which is what it is for. It used to outlive the window -- a module
// constant lives as long as the page -- so closing the explorer and reopening it served the same levels again,
// deleted folders included, with no request to the server at all. It is emptied at every opening.
let TREE_CACHE = {};
async function treeNiveau(chemin){
  if(TREE_CACHE[chemin]) return TREE_CACHE[chemin];
  const u = API + '/disk/tree' + (chemin ? ('?path=' + encodeURIComponent(chemin)) : '');
  const r = await fetch(u, {headers:{Authorization:'Bearer '+TOKEN}});
  if(!r.ok){ const j = await r.json().catch(()=>({})); throw new Error(j.error || ('HTTP '+r.status)); }
  const j = await r.json();
  TREE_CACHE[chemin||''] = j;
  return j;
}
function treeRowHtml(e){
  const button = '<button class="tree-open" data-path="'+esc(e.path).replace(/"/g,'&quot;')+'" title="Ouvrir ce dossier dans l\u2019explorateur Windows">\u2197</button>';
  const entete = '<span class="tree-n">'+esc(e.n)+'</span>'
    + '<span class="tree-s">'+esc(e.size||'')+'</span>'
    + '<span class="tree-p">'+esc(String(e.pct==null?'':e.pct))+' %</span>'
    + button;
  return '<details class="tree-node" data-path="'+esc(e.path).replace(/"/g,'&quot;')+'">'
    + '<summary>'+entete+'</summary>'
    + '<div class="tree-kids"><div class="tree-attente"></div></div></details>';
}
function treeCorpsHtml(niveau){
  const enfants = (niveau.children||[]);
  const fileList = (niveau.files||[]);
  let html = enfants.map(treeRowHtml).join('');
  if(niveau.others && niveau.others.c){
    html += '<div class="tree-leaf tree-mut">'+niveau.others.c+' autres dossiers<span class="tree-s">'+esc(niveau.others.size)+'</span></div>';
  }
  html += fileList.map(f=>'<div class="tree-leaf tree-file">'+esc(f.n)+'<span class="tree-s">'+esc(f.size||'')+'</span></div>').join('');
  if(!html) html = '<div class="tree-leaf tree-mut">Ce dossier ne contient rien de mesurable.</div>';
  return html;
}
// WHAT THE WAIT IS ACTUALLY WAITING FOR, and for how long it may last.
//
// A dot-dot-dot says a request is in flight and nothing else, so a wait of twenty seconds reads as a freeze. The
// owner, on 01/12: the loader did not represent a loading at all. What the server is
// doing is nameable -- it weighs each sub-folder by walking its files -- and it is BOUNDED, twenty seconds for
// the whole level. So the wait says the thing, counts the seconds, and names the ceiling it cannot pass.
//
// NO PROGRESS BAR. The server does not know how many files it is about to find, so a bar would have to invent
// its own filling, and an invented bar lies twice: it promises an end it cannot see, and it hides the stall.
const TREE_CEILING_S = 20;
function treeWaitStart(zone){
  const t0 = Date.now();
  const paint = ()=>{
    const s = Math.round((Date.now() - t0) / 1000);
    zone.innerHTML = '<div class="tree-attente"><span class="spin"></span> '
      + 'Pesée du contenu… ' + s + ' s'
      + (s >= 3 ? ' <span class="tree-mut">(au plus ' + TREE_CEILING_S + ' s, puis ce qui a été mesuré)</span>' : '')
      + '</div>';
  };
  paint();
  return setInterval(paint, 1000);
}
// A folder is fetched on its FIRST opening only; after that it is cached.
function treeBrancher(racineEl){
  racineEl.querySelectorAll('details.tree-node').forEach(d=>{
    if(d.dataset.pret) return;
    d.dataset.pret = '1';
    d.addEventListener('toggle', async ()=>{
      if(!d.open || d.dataset.charge) return;
      d.dataset.charge = '1';
      const zone = d.querySelector('.tree-kids');
      // THE COUNTER IS STOPPED WHATEVER HAPPENS, answer or failure: an interval left running repaints over the
      // result and never stops, in a dialog the user may keep open for minutes.
      const tic = treeWaitStart(zone);
      try{
        const niveau = await treeNiveau(d.dataset.path);
        clearInterval(tic);
        zone.innerHTML = treeCorpsHtml(niveau);
        treeBrancher(zone);
        treeBrancherOuvrir(zone);
      }catch(e){
        clearInterval(tic);
        d.dataset.charge = '';
        zone.innerHTML = '<div class="tree-leaf tree-mut">Lecture impossible : '+esc(e.message||String(e))+'</div>';
      }
    });
  });
}
function treeBrancherOuvrir(zone){
  zone.querySelectorAll('.tree-open').forEach(b=>{
    if(b.dataset.pret) return;
    b.dataset.pret = '1';
    b.onclick = async ev=>{
      ev.preventDefault(); ev.stopPropagation();
      try{ await doAction('open-scan-folder', 'storage', false, L('ui.ouvrir-le-dossier'), '', b, { path: b.dataset.path }, 'manual', false); }
      catch(e){ toast(L('ui.ouverture-impossible')+(e.message||e)); }
    };
  });
}
export async function ouvrirArborescence(){
  TREE_CACHE = {};
  HDS.open({ title:L('ui.arborescence-du-disque'), variant:'info',
             html:'<div class="hds-loading"><span class="spin"></span> Lecture du premier niveau\u2026</div>' });
  try{
    const niveau = await treeNiveau('');
    const el = document.querySelector('.hds-body') || document.getElementById('hdsBody');
    const html = '<p class="hds-intro">'+esc(niveau.path)+L('ui.u2014-u00e9pliez-un-dossier')
      + 'Chaque niveau est demand\u00e9 au serveur au moment o\u00f9 il s\u2019ouvre.</p>'
      + '<div class="tree-root">'+treeCorpsHtml(niveau)+'</div>';
    if(el){ el.innerHTML = html; treeBrancher(el); treeBrancherOuvrir(el); }
  }catch(e){
    const el = document.querySelector('.hds-body') || document.getElementById('hdsBody');
    if(el) el.innerHTML = '<p class="hds-intro">Lecture impossible : '+esc(e.message||String(e))+'</p>';
  }
}
// THE PROGRESS BLOCK (Field.progress contract). At the top, the item under way: its title, what it is doing, its bar,
// and in plain words if it has stopped progressing or has failed. Below, each item with its state. At the bottom, the total.
