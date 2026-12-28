% 两个电压都是有效值。电阻用欧姆，功率用瓦。
V1_mV = 200;
V1 = V1_mV*1e-3;
V2 = 0.4;
R = 100;
P1 = V1^2/R;
P2 = V2^2/R;
ratio = V2/V1
powerRatio = P2/P1
fromVoltage_dB = 20*log10(ratio)
fromPower_dB = 10*log10(powerRatio)
