% 第 3 章 3.5.4　判断计算结果。教学数据，仅需基础 MATLAB。
% 单独运行，先保留旧功率，再验证这次计算的结果。
format short
format compact

disp('【练习 1　同一个电阻的三次功率】')
p_W = [2 4 8];
v = [2 3 4];
try
    p_W = v^2/2
    error('行向量的矩阵平方应当报错')
catch err
    assert(strcmp(err.identifier,'MATLAB:mpower:notScalarAndSquareMatrix'))
    disp(err.message)
end
p_W
assert(isequal(p_W,[2 4 8]))
p_W = v.^2/2
assert(isequal(p_W,[2 4.5 8]))

disp('【练习 2　保留两路读数的原始次序】')
left = [0 2 4 1];
right = [0 2 0 3];
total = left + right
r = (left-right)./total
ok = isfinite(r)
assert(isequal(total,[0 4 4 4]))
assert(isequaln(r,[NaN 0 1 -0.5]))
assert(isequal(ok,logical([0 1 1 1])))

disp('【复验　交换左右通道】')
swapped = (right-left)./total
assert(isequaln(swapped,[NaN 0 -1 0.5]))
assert(isequaln(swapped,-r))
% 核实原顺序的逐笔判定与整批结论。
pass = (total > 0) & ok;
accepted = all(pass);
assert(isequal(pass,logical([0 1 1 1])) && ~accepted)
disp('DIAGNOSIS_CHECKS_OK')
