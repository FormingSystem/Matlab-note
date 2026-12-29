%% 【01】 把右端移到左端
y = @(x) x.^2;
target = 2;
r = @(x) y(x)-target;
disp([r(1) r(2)])
[x0,fval,flag] = fzero(r,[1 2]);
fprintf('x = %.16g\n',x0)
fprintf('r = %.4g\n',fval)
disp(flag)
ok = flag==1 && x0>=1 && x0<=2 ...
    && abs(x0^2-2)<=1e-12;
disp(ok)

%% 【02】 只给一个出发点
r = @(x) x.^2-2;
[a,~,fa] = fzero(r,-1);
[b,~,fb] = fzero(r,1);
fprintf('%12.9f  %d\n',a,fa)
fprintf('%12.9f  %d\n',b,fb)
disp(abs([a b].^2-2)<=1e-12)

%% 【03】 两端同号时会怎样
y = @(x) (x-2).^2;
r = @(x) y(x)-1;
disp(r([0 2 4]))
try
    x0 = fzero(r,[0 4]);
catch err
    disp(err.identifier(1:13))
    disp(err.identifier(14:end))
end

%% 【04】 把一个区间分成两段
y = @(x) (x-2).^2;
r = @(x) y(x)-1;
[a,~,fa] = fzero(r,[0 2]);
[b,~,fb] = fzero(r,[2 4]);
x = [a;b];
disp([x y(x) r(x)])
ok = [fa;fb]==1 & abs(y(x)-1)<=1e-12;
disp(ok)

%% 【05】 少写一个零也能代回吗
p = [1 0 -4];
z = sort(roots(p));
disp([z polyval(p,z) z.^2-4])
q = [1 -4];
w = roots(q);
disp([w polyval(q,w) w.^2-4])
fprintf('%.17g  %d\n',z(2),z(2)<=2)
fprintf('%d  %d\n',abs(z.^2-4)<=1e-12)

%% 【06】 重复的根和非实根
u = roots([1 -4 4]);
v = roots([1 0 4]);
disp(u)
disp(v)
disp([numel(u) numel(v)])

%% 【07】 分压电路能达到目标吗
V = @(R) 5*R./(1000+R);
for goal = [3 0 4]
    R = NaN;
    ok = false;
    if goal>=V(0) && goal<=V(2000)
        r = @(R) V(R)-goal;
        [R,~,flag] = fzero(r,[0 2000]);
        ok = flag==1 && R>=0 && R<=2000 ...
            && abs(5*R/(1000+R)-goal)<=1e-10;
    end
    fprintf('%g  %4.8g  %d\n',goal,R,ok)
end

%% 【08】 R1 求的是哪条曲线的零点
y = @(x) 2*x+1;
a = fzero(y,[-1 4]);
b = fzero(@(x) y(x)-7,[-1 4]);
disp([a y(a);b y(b)])

%% 【09】 D1 检查缺失的幂次
q = [1 -4 0];
p = [1 0 -4 0];
x = [0;2];
disp([x polyval(q,x) x.^3-4*x])
z = sort(roots(p));
disp([z z.^3-4*z])

%% 【10】 P1 交付全部合格输入
p = [-1 4 -3];
z = roots(p);
x = sort(z(z>=0 & z<=4));
err = @(v) abs(v.*(4-v)-3);
basic = @(v) isa(v,'double') && isreal(v) ...
    && isequal(size(v),[2 1]) ...
    && v(1)<v(2) && all(err(v)<=1e-10);
both = @(v) basic(v) && v(1)>=0 && v(2)<=4 ...
    && v(1)<2 && v(2)>2;
disp([x err(x)])
bad = [1;1+1e-12];
other = [1+1e-12i;3];
disp([basic(x) both(x);basic(bad) both(bad); ...
      basic(other) both(other)])

%% 【11】 P2 改换电源和上臂电阻
V = @(R) 3.3*R./(2200+R);
r = @(R) V(R)-1.1;
disp([r(0) r(2000)])
[R,~,flag] = fzero(r,[0 2000]);
disp(R)
ok = flag==1 && R>=0 && R<=2000 ...
    && abs(3.3*R/(2200+R)-1.1)<=1e-10;
disp(ok)
