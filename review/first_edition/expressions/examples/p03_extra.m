% 第 3 章章末选读练习。位移和距离用 mm，电压用 V，电阻用 Ω，功率用 mW。
format short
format compact

disp('【章末 P3　到达上限与越过上限】')
u = [-2 -1 0 3 6];
displayAt = @(p) min(max(p,-1),3);
distance = @(p) sqrt(p.^2+4^2);
shown = displayAt(u)
u > 3
[distance(u(5)) distance(shown(5))]
assert(isequal(shown,[-1 -1 0 3 3]))
assert(isequal(u>3,logical([0 0 0 0 1])))
assert(distance(u(5))==sqrt(52))
assert(distance(shown(5))==5)

disp('【章末 P3　只换最后一项】')
u = [-2 -1 0 3 2];
shown = displayAt(u)
u > 3
[distance(u(5)) distance(shown(5))]
assert(isequal(shown,[-1 -1 0 3 2]))
assert(~any(u>3))
assert(distance(u(5))==sqrt(20))
assert(distance(shown(5))==sqrt(20))

disp('【章末 P4　比较原始值与显示值】')
V = [0.2 0.4 0.8];
R = [100 400 400];
mW = @(v,r) (v.^2)./r*1e3;
shown = min(V,0.4)
measured = mW(V,R)
inferred = mW(shown,R)
assert(isequal(shown,[0.2 0.4 0.4]))
assert(max(abs(measured-[0.4 0.4 1.6]))<1e-12)
assert(max(abs(inferred-0.4))<1e-12)

disp('【章末 P4　还原三次功率的相对变化】')
level = @(p) 10*log10(p./p(1));
level(measured)
level(inferred)
possible = [0.4 0.8];
min(possible,0.4)
mW(possible,400)
assert(max(abs(level(measured)-[0 0 6.0206]))<5e-5)
assert(max(abs(level(inferred)))<1e-12)
assert(isequal(min(possible,0.4),[0.4 0.4]))
assert(max(abs(mW(possible,400)-[0.4 1.6]))<1e-12)
disp('P03_EXTRA_OK')
