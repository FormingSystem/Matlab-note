%% 【01】 V01　两个反向时刻
s = @(t) t.^3-9*t.^2+15*t;
v = @(t) 3*(t-1).*(t-5);
a = @(t) 6*(t-3);
t = [0 1 5 6];
x = s(t);
fprintf('    t         s\n')
fprintf('%5.1f %9.5f\n',[t;x])
fprintf('distance = %.5f\n',sum(abs(diff(x))))
fprintf('v(3)=%.5f  a(1)=%.5f\n',v(3),a(1))

%% 【02】 V02　过峰后继续回程
s = @(t) 8*t./(t.^2+4);
v = @(t) 8*(4-t.^2)./(t.^2+4).^2;
a = @(t) 16*t.*(t.^2-12)./(t.^2+4).^3;
t = [0 2 6];
x = s(t);
fprintf('    t         s\n')
fprintf('%5.1f %9.5f\n',[t;x])
fprintf('distance = %.5f\n',sum(abs(diff(x))))
fprintf('v(3)=%.5f  a(1)=%.5f\n',v(3),a(1))

%% 【03】 V03　一个周期内的路程
s = @(t) 2*sinpi(t/3);
v = @(t) 2*pi/3*cospi(t/3);
a = @(t) -2*(pi/3)^2*sinpi(t/3);
t = [0 1.5 4.5 6];
x = s(t);
fprintf('    t         s\n')
fprintf('%5.1f %9.5f\n',[t;x])
fprintf('distance = %.5f\n',sum(abs(diff(x))))
fprintf('v(3)=%.5f  a(1)=%.5f\n',v(3),a(1))

%% 【04】 V04　由静止出发再折返
s = @(t) t.^2.*exp(-t);
v = @(t) t.*(2-t).*exp(-t);
a = @(t) (t.^2-4*t+2).*exp(-t);
t = [0 2 6];
x = s(t);
fprintf('    t         s\n')
fprintf('%5.1f %9.5f\n',[t;x])
fprintf('distance = %.5f\n',sum(abs(diff(x))))
fprintf('v(3)=%.5f  a(1)=%.5f\n',v(3),a(1))

%% 【05】 V05　速度图的高度和斜率
t = [0.5 1.5 2.5 3.5];
v = [4-(t-1).^2;t.*(t-2)];
a = [-2*(t-1);2*(t-1)];
p = v.*a;
fprintf('  t     pA     pB\n')
fprintf('%3.1f %6.2f %6.2f\n',[t;p])

%% 【06】 V06　位置图的切线
t = [0.5 1.5 2 2.5 3.5];
v = [3*(t-1).*(t-3);3*(t-2).^2];
a = 6*(t-2);
fprintf('  t     vA     vB     a\n')
fprintf('%3.1f %6.2f %6.2f %5.1f\n',[t;v;a])

%% 【07】 V07　穿过横轴和沿着横轴
t = [0 2 3 4 6 8];
v = [-2 2 2 0 0 -2];
z = t(1)-v(1)*diff(t(1:2))/diff(v(1:2));
idx = find(v(1:end-1)==0 & v(2:end)==0);
fprintf('cross = %.1f s\n',z)
fprintf('rest = %.1f to %.1f s\n',t(idx),t(idx+1))

%% 【08】 V08　加速度与折点
t = [0 2 3 4 6 8];
v = [-2 2 2 0 0 -2];
a = diff(v)./diff(t);
fprintf('from  to     a\n')
fmt = '%4g %3g %5.1f\n';
fprintf(fmt,[t(1:end-1);t(2:end);a])
fprintf('jumps = %d\n',nnz(diff(a)~=0))

%% 【09】 V09　从高处向上抛出
H = @(t) 20+16*t-4*t.^2;
v = @(t) 16-8*t;
r = roots([-4 16 20]);
land = r(r>0);
t = [1 2 3 land];
fprintf('  t    height     v\n')
fprintf('%3g %9.3f %5g\n',[t;H(t);v(t)])

%% 【10】 V10　同一高度的两次通过
H = @(t) 20*t-5*t.^2;
v = @(t) 20-10*t;
u = sort(roots([-5 20 -15])).';
fprintf('peak = %g m\n',H(2))
fprintf('  t   H    v\n')
fprintf('%3g %3g %4g\n',[u;H(u);v(u)])

%% 【11】 V11　换一种重力条件
H = @(t) 12*t-2*t.^2;
v = @(t) 12-4*t;
u = sort(roots([-2 12 -10])).';
fprintf('v(2) = %g m/s\n',v(2))
fprintf('  t   H    v\n')
fprintf('%3g %3g %4g\n',[u;H(u);v(u)])

%% 【12】 V12　指定速度与加速度为零
p = [1 -4 -6 9 0];
v = polyder(p);
a = polyder(v);
r = roots(v-[0 0 0 9]);
z = roots(a);
t = sort([r(r>=0);z(z>=0)]).';
fprintf('      t        v        a\n')
fmt = '%7.4f %8.3f %8.3f\n';
fprintf(fmt,[t;polyval(v,t);polyval(a,t)])

%% 【13】 V13　正方形焊盘
x = 12; h = 0.08;
d = 2*x;
exact = (x+h)^2-x^2;
est = d*h;
fprintf('slope = %.2f\n',d)
fprintf('estimate = %.4f\n',est)
fprintf('actual = %.4f\n',exact)
fprintf('miss = %.4f\n',exact-est)

%% 【14】 V14　立方体的三条棱一起变
x = 4; h = 0.1;
d = 3*x^2;
exact = (x+h)^3-x^3;
fprintf('slope = %.2f\n',d)
fprintf('half area = %.2f\n',6*x^2/2)
fprintf('estimate = %.3f\n',d*h)
fprintf('actual = %.3f\n',exact)

%% 【15】 V15　圆片的外圈
r = 3;
b = [4 3.2 3.01];
m = pi*(b.^2-r^2)./(b-r);
d = 2*pi*r;
fprintf(' end      avg   excess\n')
fprintf('%4.2f %8.4f %8.4f\n',[b;m;m-d])
fprintf('slope = %.4f\n',d)

%% 【16】 V16　圆环前沿匀速扩大
t = [1 2 4];
r = 25*t;
d = 2*pi*r;
p = 25*d;
fprintf('  t    dA/dr      dA/dt\n')
fprintf('%3g %8.2f %10.2f\n',[t;d;p])

%% 【17】 V17　球面的面积随半径变化
r = [5 10 15];
h = 0.02;
S = @(x) 4*pi*x.^2;
d = 8*pi*r;
c = (S(r+h)-S(r-h))/(2*h);
fprintf(' r     slope     check\n')
fprintf('%2g %9.4f %9.4f\n',[r;d;c])

%% 【18】 V18　薄球壳的体积
r = 4;
b = [6 4.5 4.05];
m = (4*pi/3)*(b.^3-r^3)./(b-r);
d = 4*pi*r^2;
fprintf(' end       avg    excess\n')
fprintf('%4.2f %9.4f %9.4f\n',[b;m;m-d])
fprintf('area = %.4f\n',d)

%% 【19】 V19　沿杆的质量分布
M = @(x) (x-2).^3+3*x+8;
x = [0 1 2 3 5];
d = 3*(x-2).^2+3;
fprintf(' x    mass   density\n')
fprintf('%2g %7g %9g\n',[x;M(x);d])

%% 【20】 V20　剩余体积和排出速率
t = [0 5 10 20 30];
V = 900*(1-t/30).^2;
d = -60*(1-t/30);
fprintf('  t    V    dV/dt   out\n')
fprintf('%3g %4g %8g %5g\n',[t;V;d;-d])

%% 【21】 V21　电流最小的时刻
Q = @(t) t.^3-6*t.^2+14*t+7;
t = [0.5 1 2 3];
I = 3*(t-2).^2+2;
h = 0.01;
c = (Q(t+h)-Q(t-h))/(2*h);
fprintf('  t        I    check\n')
fprintf('%3g %8.4f %8.4f\n',[t;I;c])

%% 【22】 V22　引力随距离变化
k = 4*9^3/2;
F = @(r) k./r.^2;
r = [9 6];
d = -2*k./r.^3;
h = 0.001;
c = (F(r+h)-F(r-h))/(2*h);
fprintf(' r     F     dF/dr     check\n')
fprintf('%2g %5.2f %9.4f %9.4f\n',[r;F(r);d;c])
