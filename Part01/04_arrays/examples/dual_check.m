% 每帧依次为秒、甲、乙。电压单位为 mV。
raw = [0 1 7 1 -1 13 4 6 8 8 7 6];
D = reshape(raw,3,[]).';
ok = all(D(:,2:3) ~= -1,2);
id = find(ok);
U = D(ok,2:3) - [1 2];
y = U * [0.5;0.5];
report = [id U y]
r = id(y == max(y));
peaks = [r D(r,1)]
when = D(id(all(U >= 5,2)),1)
