import json, sys, os
os.chdir(r"D:/Noova Finance")
es=json.load(open('lib/l10n/app_es.arb',encoding='utf-8'))
en=json.load(open('lib/l10n/app_en.arb',encoding='utf-8'))
def real(d): return {k for k in d if not k.startswith('@')}
esr,enr=real(es),real(en)
print('es real keys',len(esr),'en real keys',len(enr))
print('es-only real:',sorted(esr-enr))
print('en-only real:',sorted(enr-esr))
bad_meta=[k for k in es if k.startswith('@') and not k.startswith('@@') and k[1:] not in es]
print('orphan @meta count:',len(bad_meta),bad_meta[:20])
