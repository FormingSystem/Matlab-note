%% 【01】 一列坐标配一列残差
x = [0 1 -8];
y = [0 -1 0];
A = y.^2-2*x.^2.*(x+8);
B = (y+1).^2.*(y+9)-x.^2;
c = [0;2];
R = A-c.*B;
fprintf('size = %d by %d\n',size(R))
fprintf('c    P1    P2    P3\n')
fprintf('%d %5d %5d %5d\n',[c R].')

%% 【02】 改变步长再数变号区间
g = @(y) (y+1).^2.*(y+9);
p = @(y) (y.^2-16*g(y)).^2-4*g(y).^3;
fprintf('  step   changes   zeros\n')
for n = [10 100 1000]
    t = (-9*n:2*n)/n;
    z = p(t);
    s = z(1:end-1).*z(2:end)<0;
    fprintf('%.3f %8d %7d\n',1/n,nnz(s),nnz(z==0))
end

%% 【03】 同号的两端能夹住两个根吗
g = @(y) (y+1).^2.*(y+9);
p = @(y) (y.^2-16*g(y)).^2-4*g(y).^3;
t = [-1.100 -1.097 -1.090];
fprintf('     y          p(y)\n')
fprintf('%7.3f   %+12.8f\n',[t;p(t)])
a = fzero(p,t(1:2));
b = fzero(p,t(2:3));
fprintf('roots %.7f %.7f\n',a,b)

%% 【04】 由纵坐标恢复横坐标
g = @(y) (y+1).^2.*(y+9);
p = @(y) (y.^2-16*g(y)).^2-4*g(y).^3;
t = (-9000:2000)/1000;
z = p(t);
j = find(z(1:end-1).*z(2:end)<0);
assert(numel(j)==9)
y = zeros(size(j));
for k = 1:numel(j)
    y(k) = fzero(p,t(j(k):j(k)+1));
end
x = y.^2./(2*g(y))-8;
fprintf('count = %d\n',numel(y))
fprintf(' id        x          y\n')
q = [1:4 9];
fprintf('%3d %10.6f %10.6f\n',[q;x(q);y(q)])

%% 【05】 用九个点核对五条曲线
g = @(y) (y+1).^2.*(y+9);
p = @(y) (y.^2-16*g(y)).^2-4*g(y).^3;
t = (-9000:2000)/1000; z = p(t);
j = find(z(1:end-1).*z(2:end)<0);
assert(numel(j)==9); y = zeros(size(j));
for k = 1:numel(j)
    y(k) = fzero(p,t(j(k):j(k)+1));
end
x = y.^2./(2*g(y))-8; q = 5:8;
fprintf('%3d %10.6f %10.6f\n',[q;x(q);y(q)])
A = y.^2-2*x.^2.*(x+8); B = g(y)-x.^2;
c = [0;2;5;10;-3];
ok = max(abs(A-c.*B),[],2)<1e-8;
fprintf(' c %3d%3d%3d%3d%3d\n',c)
fprintf('ok %3d%3d%3d%3d%3d\n',ok)

%% 【06】 把显示值送回原式
g = @(y) (y+1).^2.*(y+9);
p = @(y) (y.^2-16*g(y)).^2-4*g(y).^3;
v = fzero(p,[-9 -8.9]);
u = v^2/(2*g(v))-8;
x = [u round(u,6)];
y = [v round(v,6)];
A = y.^2-2*x.^2.*(x+8);
R = A-10*(g(y)-x.^2);
fprintf('x = %.6f   y = %.6f\n',[x;y])
fprintf('under 1e-8: %d %d\n',abs(R)<1e-8)
fprintf('rounded R = %+.3e\n',R(2))

%% 【07】 同一横坐标下的高度
x = 0.4;
c = [1 0 -1/4 -4];
v = (1-x^2)./(1+c*x^2);
fprintf('    c        y^2     upper y\n')
fprintf('%5.2f %10.6f %10.6f\n',[c;v;sqrt(v)])

%% 【08】 竖线与外支相交吗
c = -1/4;
x = [0 1 1.5 2 3];
d = 1+c*x.^2;
v = NaN(size(x));
ok = d~=0;
v(ok) = (1-x(ok).^2)./d(ok);
fprintf('  x       d      y^2\n')
fprintf('%3.1f %7.4f %8.3f\n',[x;d;v])

%% 【09】 被除法漏掉的点
c = -1;
x = [0 1 1 1 1.5];
y = [1 0 1 2 -1];
r = x.^2+y.^2+c*x.^2.*y.^2-1;
v = (1-x.^2)./(1+c*x.^2);
fprintf('   x    y    R   ratio\n')
fprintf('%4.1f %4.1f %4d %7g\n',[x;y;r;v])

%% 【10】 两个系数分别为零
c = -1;
x = [0 1 1 0];
y = [1 0 1 0];
R = x.^2+y.^2+c*x.^2.*y.^2-1;
A = x.*(1+c*y.^2);
B = y.*(1+c*x.^2);
fprintf('x y   R   A   B\n')
fprintf('%d %d %3d %3d %3d\n',[x;y;R;A;B])

%% 【11】 两个公共点与一个试探点
x = [0 0.1 0.05];
y = x.^2;
A = y-x.^2;
B = y-0.1*x;
c = [0;2;5];
R = A-c.*B;
fprintf('c    left   right   test\n')
fprintf('%d %7.4f %7.4f %7.4f\n',[c R].')

%% 【12】 扩大方窗后给出一组见证点
c = [-1/16 -1/4 -1];
x = 6;
v = (4-x^2)./(1+c*x^2);
y = sqrt(v);
r = x^2+y.^2+c*x^2.*y.^2-4;
fprintf('       c      y     check\n')
fprintf('%8.4f %8.4f %5d\n',[c;y;abs(r)<1e-12])
