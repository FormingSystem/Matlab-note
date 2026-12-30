%% 【01】 在同一点接上两条直线
left = [0.8 0];
right = [-1.6 0];
for x = [-1 0 1]
    if x < 0
        y = polyval(left,x);
    else
        y = polyval(right,x);
    end
    fprintf('%2d %4.1f\n',x,y)
end
fprintf('slopes %.1f %.1f\n',left(1),right(1))

%% 【02】 从起点高度和两端斜率求二次式
M = [0 0 1; 0 1 0; 60 1 0];
d = [0; 0.8; -1.6];
c = M\d;
f = c.';
fprintf('rank %d\n',rank(M))
fprintf('f %.2f %.2f %.2f\n',f)
s = polyval(polyder(f),[0 30]);
fprintf('slope %.1f %.1f\n',s)

%% 【03】 量出高度差并核对右直线
f = [-0.04 0.8 0];
y = polyval(f,[0 30]);
change = y(2)-y(1);
k = -1.6;
right = [k y(2)-k*30];
fprintf('change %.1f m\n',change)
fprintf('right %.1f %.1f\n',right)
fprintf('at 30: %.1f %.1f\n', ...
    y(2),polyval(right,30))

%% 【04】 同一接头分别代入左右两段
f = [-0.04 0.8 0];
L = [0.8 0];
R = [-1.6 36];
jet = @(p,x) [polyval(p,x) ...
    polyval(polyder(p),x) ...
    polyval(polyder(polyder(p)),x)];
v = [jet(L,0); jet(f,0); jet(f,30); jet(R,30)];
fprintf('     y   slope     d2\n')
fprintf('%6.1f %7.1f %6.2f\n',v.')

%% 【05】 十一行方程给出三组系数
[A,d] = ride_system(3,27);
fprintf('size %d %d rank %d\n',size(A),rank(A))
z = A\d;
g = z(1:4).';
q = z(5:7).';
h = z(8:11).';
fprintf('g %.7f %.7f\n',g+0)
fprintf('q %.6f %.6f %.6f\n',q)
fprintf('h %.7f %.7f\n',h)

%% 【06】 把五段曲线两两配对
[A,d] = ride_system(3,27);
z = A\d;
p = [0 0 0.8 0; z(1:4).'; 0 z(5:7).'; ...
     z(8:11).'; 0 0 -1.6 36];
x = [0 3 27 30];
jet = @(c,t) [polyval(c,t) ...
    polyval(polyder(c),t) ...
    polyval(polyder(polyder(c)),t)];
for j = 1:4
    L = jet(p(j,:),x(j));
    R = jet(p(j+1,:),x(j));
    ok = all(abs(L-R) < [1e-9 1e-10 1e-11]);
    fprintf('%2d %7.3f %6.3f %6.3f %d\n', ...
        x(j),round(L,3)+0,ok)
end

%% 【07】 移动第二个内接点
for b = [27 25]
    [A,d] = ride_system(3,b);
    z = A\d;
    h = z(8:11).';
    gap = polyval(h,30)-(-12);
    tol = [1e-9;1e-10;1e-11];
    t = [tol;tol;tol;tol(2:3)];
    inside = all(abs(A*z-d) < t);
    fprintf('b=%d rank=%d pass=%d\n', ...
        b,rank(A),inside)
    fprintf('end %.6f m\n',polyval(h,30))
    fprintf('gap %.6f m\n',round(gap,6)+0)
end

%% 【08】 接点归属和二阶导数
for k = [1 -1]
    p = [k 0 0];
    s = polyder(p);
    t = polyder(s);
    fprintf('%d %d %d\n',polyval(p,0), ...
        polyval(s,0),polyval(t,0))
end

%% 【09】 抬高出口直线
[A,d] = ride_system(3,27);
z = A\d;
h = z(8:11).';
right = [-1.6 37];
gap = polyval(h,30)-polyval(right,30);
fprintf('rank %d\n',rank(A))
fprintf('gap %.2f m\n',gap)
fprintf('slope %.2f %.2f\n', ...
    polyval(polyder(h),30),right(1))

%% 【10】 改用一对新坡度
[A,d] = ride_system(3,27);
u = 0.6;
v = -1;
d([2 10]) = [u;v];
z = A\d;
g = z(1:4).';
h = z(8:11).';
target = 30*(u+v)/2;
fprintf('slope %.1f %.1f\n', ...
    polyval(polyder(g),0),polyval(polyder(h),30))
fprintf('end %.2f ref %.2f\n', ...
    polyval(h,30),target)
fprintf('shift %.2f m\n',polyval(h,30)+12)
