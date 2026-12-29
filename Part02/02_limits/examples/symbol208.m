%% 【01】 指定变量求导再代值
z = sym('z');
F = z^3-3*z+2;
M = diff(F,z);
disp(M)
v = subs(M,z,[0 2]);
fprintf('%g %g\n',double(v))
