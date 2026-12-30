%% 【01】 L1 同斜率的两条切线
a = [1 -2 2];
d = -a/4;
m = 2*a;
b1 = (2+a.^2)-m.*a;
b2 = (-3-4*d.^2)-m.*d;
db = b1-b2;
ok = (m == -8*d) & (db == 0);
fprintf(' a     d  m    b1    b2    db ok\n')
fprintf('%2g %5.2f %2g %5g %5g %5g %2d\n', ...
    [a;d;m;b1;b2;db;ok])

%% 【02】 L2 把候选直线放回原式
a = [-2 2];
d = -a/4;
m = 2*a;
b = 2-a.^2;
u = (m.*a+b)-(2+a.^2);
v = (m.*d+b)-(-3-4*d.^2);
s = m-(-8*d);
fprintf(' m  b    a     d  u  v  s\n')
fprintf('%2g %2g  %3g %5.1f %2g %2g %2g\n', ...
    [m;b;a;d;u;v;s])

%% 【03】 L3 一列横坐标与四种参数
z = [-1;0;1;2;5];
x = exp(z/3);
c = [-0.1 0 0.1 1/(3*exp(1))];
R = log(x)-x.^3.*c;
fprintf(' z   neg   zero  pos   edge\n')
fprintf('%2d %5.1f %5.1f %5.1f %5.1f\n', ...
    [z R].')

%% 【04】 L4 临界值的两侧
edge = 1/(3*exp(1));
c = edge*[0.999 1 1.001];
x = exp(1/3);
R = log(x)-c*x^3;
d = 1/x-3*c*x^2;
fprintf('       c          R         d\n')
fprintf('%.7f %10.2e %9.2e\n',[c;R;d])
