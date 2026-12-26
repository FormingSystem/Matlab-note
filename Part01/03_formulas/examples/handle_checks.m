% 第 3 章 3.6.5　比较规则和计算结果。仅用基础 MATLAB。
% 数据均为教学构造值，输入码无量纲。
format short
format compact

disp('【练习 1　修改增益】')
gain = 2;
meter = @(n) gain.*n+1;
keep = meter;
first = meter(3);
gain = 4;
before = meter(3)
meter = @(n) gain.*n+1;
after = meter(3)
[first keep(3) after]
assert(isequal([first before keep(3) after],[7 7 7 13]))
assert(keep(0) == meter(0) && keep(1) ~= meter(1))

disp('【练习 2　由电压求功率】')
codes = [0 2 6];
readA = @(n) 5.*(n-2);
readB = @(n) 10.*(n-2);
powerAt = @(readV,n,R) readV(n).^2./R;
v_mV = readA(codes)
pA_uW = powerAt(readA,codes,10)
pB_uW = powerAt(readB,codes,10)
assert(isequal(v_mV,[-10 0 20]))
assert(isequal(pA_uW,[10 0 40]))
assert(isequal(pB_uW,[40 0 160]))

disp('【复验　只改变电阻】')
pHalf_uW = powerAt(readA,codes,20)
assert(isequal(pHalf_uW,[5 0 20]))
assert(isequal(pB_uW,4*pA_uW) && isequal(2*pHalf_uW,pA_uW))
disp('HANDLE_CHECKS_OK')
