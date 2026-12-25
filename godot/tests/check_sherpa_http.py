import hashlib, http.client, sys

port = int(sys.argv[1])
prefix = '/__sherpa__/'
expected = {
    'sherpa1.7e3.html': 'bf6e7bc448e801eaad05516688ec2ee0d151d9b1f96a0d90e931a3c418f8a9de',
    'empty-notebook.html': '8b727731a555e34fc26320289fbea925ae0987650d9af9a7b2990904abe596b3',
}
def req(method,path,body=None,headers=None):
    connection = http.client.HTTPConnection('127.0.0.1', port, timeout=5)
    connection.request(method, path, body=body,headers=headers or {})
    response = connection.getresponse()
    result = response.status, dict(response.getheaders()), response.read()
    connection.close()
    return result

for name,sha in expected.items():
    path=prefix+name
    status,headers,data=req('GET',path)
    assert status==200 and hashlib.sha256(data).hexdigest()==sha,(name,status)
    assert req('HEAD',path)[2]==b''
    assert req('HEAD',path)[0]==200
    assert req('PUT',path,b'bad')[0]==405
    assert req('DELETE',path)[0]==405
    assert req('MOVE','/probe.txt',headers={'Destination':path})[0]==403
    assert req('COPY','/probe.txt',headers={'Destination':path})[0]==403
    assert hashlib.sha256(req('GET',path)[2]).hexdigest()==sha
    print('PASS immutable exact resource',name)
assert req('GET','/probe.txt')[2]==b'probe'
assert req('GET',prefix+'unknown.html')[0]==404
assert req('GET',prefix+'empty-notebook.html')[1]['Content-Disposition']=='attachment; filename="empty-notebook.html"'
print('PASS workspace unchanged, unknown route rejected, correct empty download identity')
