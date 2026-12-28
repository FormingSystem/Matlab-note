% 第 3 章应用选读 B　电压均为有效值，负载为纯电阻。
format short
format compact

disp('【先用相等电阻检验程序】')
V1 = 0.1;
V2 = 0.2;
R1 = 50;
R2 = 50;
reported = 20*log10(V2/V1)
P1 = V1^2/R1;
P2 = V2^2/R2;
actual = 10*log10(P2/P1)
assert(abs(reported-actual)<1e-12)

disp('【改一个电阻后重新求功率】')
R2 = 100;
P2 = V2^2/R2;
[P1 P2]*1e3
actual = 10*log10(P2/P1)
over_dB = reported-actual
assert(abs(actual-3.0103)<1e-5 && abs(actual-over_dB)<1e-12)

disp('【从功率表的列记录还原电压】')
level_dBm = [-10;0;10];
R = 100;
to_mW = @(d) 10.^(d./10);
mW = to_mW(level_dBm)
V = sqrt((mW*1e-3).*R)
size(V)
assert(max(abs(mW-[0.1;1;10]))<1e-12 && isequal(size(V),[3 1]) && abs(V(3)-1)<1e-12)

disp('【独立检查电压电平和功率电平】')
dBV = 20*log10(V./1)
back_dBm = 10*log10(((V.^2)./R)./1e-3)
within = abs(back_dBm-level_dBm) < 1e-10
assert(max(abs(dBV-[-20;-10;0]))<1e-10 && all(within))

disp('【复验　功率电平不变，电阻从 100 换到 400 欧姆】')
R = 400;
new_V = sqrt((mW*1e-3).*R);
new_dBV = 20*log10(new_V./1);
delta_dB = new_dBV-dBV;
[mW V new_V delta_dB]
assert(max(abs(new_V-2*V))<1e-12)
assert(max(abs(delta_dB-20*log10(2)))<1e-10)
disp('LEVEL_CHECKS_OK')
