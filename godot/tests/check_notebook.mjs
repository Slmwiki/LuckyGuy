import fs from 'node:fs';
import vm from 'node:vm';
import zlib from 'node:zlib';
import assert from 'node:assert/strict';
const original = fs.readFileSync('data/template.html', 'utf8');
const changed = fs.readFileSync(process.argv[2], 'utf8');
const extract = (s,id) => {
  const match=s.match(new RegExp('<script id="'+id+'">([\\s\\S]*?)</script>'));
  assert.ok(match, id);
  return match[1];
};
const read = s => {
  const code=extract(s,'slm-data');
  const box=vm.createContext({});
  vm.runInContext(code,box);
  const data=vm.runInContext('({initialTiddlers, initialLog, DATA_Z, CORE_PIN_FILE})',box);
  return {...(data.DATA_Z ? JSON.parse(zlib.inflateRawSync(Buffer.from(data.DATA_Z,'base64')).toString()) : {t:data.initialTiddlers,l:data.initialLog}),pin:data.CORE_PIN_FILE};
};
const a=read(original),b=read(changed);
assert.equal(b.pin,'16264777732E8C94');
assert.equal(extract(original,'nb-core'),extract(changed,'nb-core'));
const box=vm.createContext({});
vm.runInContext(extract(changed,'nb-core'),box);
const core=vm.runInContext('createCore({})',box);
assert.ok(core.verifyCore(b.t,b.pin).ok);
for(const id of Object.keys(a.t)) assert.deepEqual(JSON.parse(JSON.stringify(b.t[id])),JSON.parse(JSON.stringify(a.t[id])));
const entries=Object.values(b.t).filter(r=>r.id.startsWith('J-'));
assert.equal(entries.length,2);
for(const rec of entries) {
  assert.equal(core.verifyChk(rec),'matches');
  assert.equal(rec.parsed.tail.fmt,2);
}
assert.equal(b.l.length,a.l.length+3);
console.log('PASS browser JS syntax, original records/log, core pin and JavaScript T.chk');
