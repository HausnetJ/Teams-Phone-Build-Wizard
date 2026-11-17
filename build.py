p=open('src/page.html').read(); b=open('src/templates/build.ps1.txt').read(); r=open('src/templates/rollback.ps1.txt').read(); d=open('src/templates/discover.ps1.txt').read(); x=open('src/templates/export3cx.ps1.txt').read(); pl=open('src/templates/pilot.ps1.txt').read(); sw=open('src/templates/swap.ps1.txt').read(); up=open('src/templates/update.ps1.txt').read(); lv=open('src/templates/live.ps1.txt').read()
for t in (b,r,d,x,pl,sw,up,lv): assert '</script' not in t.lower() and '<!--' not in t
s=p.replace('__BUILD_TEMPLATE__','\n'+b).replace('__ROLLBACK_TEMPLATE__','\n'+r).replace('__DISCOVER_TEMPLATE__','\n'+d).replace('__EXPORT3CX_TEMPLATE__','\n'+x).replace('__PILOT_TEMPLATE__','\n'+pl).replace('__SWAP_TEMPLATE__','\n'+sw).replace('__UPDATE_TEMPLATE__','\n'+up).replace('__LIVE_TEMPLATE__','\n'+lv)
assert '_TEMPLATE__' not in s
open('wizard.html','w').write(s); print('ok', len(s))
