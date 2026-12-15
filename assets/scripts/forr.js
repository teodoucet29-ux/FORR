const header=document.getElementById('header'),menuBtn=document.getElementById('menuBtn'),mobileNav=document.getElementById('mobileNav'),menuIcon=document.getElementById('menuIcon');function setMenu(open){mobileNav.classList.toggle('open',open);mobileNav.inert=!open;menuBtn.setAttribute('aria-expanded',String(open));menuBtn.setAttribute('aria-label',open?'Close menu':'Open menu');menuIcon.innerHTML=open?'<path d="m6 6 12 12M18 6 6 18" stroke="currentColor" stroke-width="1.8" stroke-linecap="round"/>':'<path d="M4 7h16M4 12h16M4 17h16" stroke="currentColor" stroke-width="1.8" stroke-linecap="round"/>'}menuBtn.addEventListener('click',()=>setMenu(menuBtn.getAttribute('aria-expanded')!=='true'));mobileNav.querySelectorAll('a').forEach(a=>a.addEventListener('click',()=>setMenu(false)));document.addEventListener('click',e=>{if(mobileNav.classList.contains('open')&&!e.composedPath().includes(header))setMenu(false)});document.addEventListener('keydown',e=>{if(e.key==='Escape'&&mobileNav.classList.contains('open')){setMenu(false);menuBtn.focus()}});addEventListener('scroll',()=>header.classList.toggle('scrolled',scrollY>10),{passive:true});document.querySelectorAll('.legacy-content table').forEach(table=>{const makeScrollable=()=>{if(table.scrollWidth>table.clientWidth+2){table.tabIndex=0;table.setAttribute('role','region');table.setAttribute('aria-label','Scrollable content table')}};makeScrollable();addEventListener('resize',makeScrollable)});

(function(){
 const progress=document.getElementById('readingProgress');
 function updateProgress(){const max=document.documentElement.scrollHeight-innerHeight;if(progress)progress.style.width=(max>0?scrollY/max*100:0)+'%'}
 addEventListener('scroll',updateProgress,{passive:true});addEventListener('resize',updateProgress);updateProgress();
 const menuBtn=document.getElementById('menuBtn'),mobileNav=document.getElementById('mobileNav');
 function syncMenu(){document.body.style.overflow=menuBtn&&menuBtn.getAttribute('aria-expanded')==='true'?'hidden':''}
 if(menuBtn){menuBtn.addEventListener('click',syncMenu);mobileNav.querySelectorAll('a').forEach(a=>a.addEventListener('click',syncMenu));document.addEventListener('keydown',e=>{if(e.key==='Escape')setTimeout(syncMenu,0);if(e.key==='Tab'&&menuBtn.getAttribute('aria-expanded')==='true'){const items=[menuBtn,...mobileNav.querySelectorAll('a')];const first=items[0],last=items[items.length-1];if(e.shiftKey&&document.activeElement===first){e.preventDefault();last.focus()}else if(!e.shiftKey&&document.activeElement===last){e.preventDefault();first.focus()}}})}
 document.querySelectorAll('a[target="_blank"]').forEach(a=>a.setAttribute('rel','noopener noreferrer'));
})();


document.addEventListener('DOMContentLoaded',function(){
 document.querySelectorAll('.rrrs-layout').forEach(function(layout){
  if(layout.querySelector('.mobile-rrrs-nav'))return;
  var sidebar=layout.querySelector('.rrrs-sidebar'),main=layout.querySelector('.rrrs-main');if(!sidebar||!main)return;
  var cell=sidebar.querySelector('td');if(!cell)return;
  var headings=Array.from(cell.children).filter(function(el){return el.tagName==='H3'}).slice(0,6);
  var nav=document.createElement('nav');nav.className='mobile-rrrs-nav';nav.setAttribute('aria-label','Recreation Site navigation');
  headings.forEach(function(h){var a=h.querySelector('a');if(!a)return;h.classList.add('original-mobile-nav');var link=document.createElement('a');link.href=a.href;link.textContent=a.textContent.trim();if(a.target)link.target=a.target;if(a.href===location.href||a.getAttribute('href')===location.hash)link.setAttribute('aria-current','page');nav.appendChild(link)});
  layout.insertBefore(nav,main);
 });
});


