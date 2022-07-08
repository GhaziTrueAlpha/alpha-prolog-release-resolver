% release(Package, Version, Dependencies).
% Dependency constraints: any | major(M) | min(Major,Minor) | exact(Version).
release(app, '3.2.0', [dep(http, major(2)), dep(json, min(1,4)), dep(auth, major(1))]).
release(app, '3.1.0', [dep(http, major(2)), dep(json, min(1,3)), dep(auth, major(1))]).
release(app, '2.9.0', [dep(http, major(1)), dep(auth, major(1))]).
release(reporting, '1.0.0', [dep(json, exact('1.2.0')), dep(metrics, any)]).
release(export_tool, '1.0.0', [dep(json, exact('1.4.0')), dep(http, major(2))]).
release(http, '2.4.0', [dep(tls, min(1,3)), dep(metrics, any)]).
release(http, '2.1.0', [dep(tls, min(1,2)), dep(metrics, any)]).
release(http, '1.8.0', [dep(tls, min(1,1))]).
release(json, '1.6.0', []).
release(json, '1.4.0', []).
release(json, '1.2.0', []).
release(auth, '1.5.0', [dep(crypto, major(2)), dep(json, min(1,4))]).
release(auth, '1.2.0', [dep(crypto, major(2)), dep(json, min(1,3))]).
release(tls, '1.4.0', [dep(crypto, major(2))]).
release(tls, '1.2.0', [dep(crypto, major(2))]).
release(crypto, '2.2.0', []).
release(crypto, '1.9.0', []).
release(metrics, '0.9.0', []).
