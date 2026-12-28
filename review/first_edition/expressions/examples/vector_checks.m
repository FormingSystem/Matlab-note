% 第 3 章 3.4.5　同一条公式处理多个值。仅需基础 MATLAB。
% 教学构造数据。按原精度核对，屏幕显示短格式。
format compact
format short
tol = 1e-10;

disp('【练习 1　一次求出两个时刻】')
target_mm = [2 1];
ratio = target_mm / 4
t_ms = -5*log(ratio)
back_mm = 4*exp(-t_ms/5)
size(t_ms)
assert(isequal(size(t_ms),[1 2]))
assert(all(abs(t_ms-[3.4657359028 6.9314718056]) < tol))
assert(all(abs(back_mm-target_mm) < tol))

disp('【练习 2　按记录核对功率】')
v = [3 5];
i_mA = [4; 2];
grid_mW = v .* i_mA
total_mW = v * i_mA
assert(isequal(grid_mW,[12 20; 6 10]) && total_mW == 22)

v = [3 5];
i_mA = [4 2];
p_mW = v .* i_mA
mixed_mW = v .* [2 4]
size(mixed_mW)
assert(isequal(p_mW,[12 10]) && isequal(mixed_mW,[6 20]))

% 次序从甲、乙改成乙、甲，两个量都随记录移动。
v = [5 3];
i_mA = [2 4];
p_mW = v .* i_mA
size(p_mW)
assert(isequal(p_mW,[10 12]))

% 重建下一节用来辨认旧值的直线预测。
x = [1 2 3];
y = 2.*x + 1
size(y)
assert(isequal(y,[3 5 7]))
disp('VECTOR_CHECKS_OK')
