%% 【01】 先保留分母，再求极限
syms z
den = z-1;
F = (z^2-1)/den;
L = limit(F,z,1);
G = simplify(F);
disp([subs(den,z,1) L subs(G,z,1)])
%% 【02】 从左、从右和两侧
syms z
F = abs(z)/z;
a = limit(F,z,0,'left');
b = limit(F,z,0,'right');
c = limit(F,z,0);
disp([a b c])
%% 【03】 无界与无穷远
syms z
F = 1/z;
disp([limit(F,z,0,'left') ...
    limit(F,z,0,'right') limit(1/z^2,z,0)])
G = z/(1+abs(z));
disp([limit(G,z,Inf) limit(G,z,-Inf)])
%% 【04】 默认变量与显式变量
syms x y
F = 2*x+y;
disp(symvar(F,1))
disp(limit(F))
disp(limit(F,3))
disp(limit(F,y,3))
%% 【05】 S1 两侧与无穷远
syms z
F = (z-2)/abs(z-2);
a = limit(F,z,2,'left');
b = limit(F,z,2,'right');
c = limit(F,z,2);
disp([a b c limit(F,z,Inf)])
