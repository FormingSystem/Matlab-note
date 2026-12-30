%% 【01】 N1 两个外层共用一个内层
x = [-1 0 1];
u = x.^2;
du = 2*x;
dF = exp(u).*du;
dG = sinh(u).*du;
fprintf(' x  u du      dF      dG\n')
fprintf('%2d %2d %2d %7.4f %7.4f\n', ...
    [x;u;du;dF;dG])

%% 【02】 N2 用两侧取值检查导数
x = [-1 0 0.5 1];
h = 1e-5;
fun = @(z) exp(z.^2);
q = (fun(x+h)-fun(x-h))./(2*h);
miss = exp(x.^2);
d = miss.*(2*x);
ok = abs(q-d)<1e-7;
fprintf('   x        q    miss ok\n')
fprintf('%4.1f %8.4f %7.4f %2d\n', ...
    [x;q;miss;ok])

%% 【03】 C01 七条规则如何变成数组运算
x = [1 2];
u = x+3;
du = ones(size(x));
v = x.^2;
dv = 2*x;
dV = @(z) 2*z;
at = dV(u);
p = du.*v+u.*dv;
q = (du.*v-u.*dv)./v.^2;
fprintf('x  prod  ratio  comp  dv\n')
fprintf('%d %5g %6g %5g %3g\n', ...
    [x;p;q;at.*du;dv])

%% 【04】 C02 二十种函数的导数和适用范围
x = [-1 0 1 2];
ok = x>1;
d = nan(size(x));
d(ok) = 1./sqrt(x(ok).^2-1);
fprintf(' x   ok   slope\n')
fprintf('%2d %4d %7.4f\n',[x;ok;d])

%% 【05】 C03 自然底数的两个刻画
n = [10 1e5 1e18];
b = 1+1./n;
p = b.^n;
fprintf('    n  b==1     power\n')
fprintf('%5g %5d %9.6f\n',[n;b==1;p])
fprintf('exp(1): %9.6f\n',exp(1))

%% 【06】 J04 根式的零点
f = @(x) sqrt(x.^2);
h = [0.1 0.01 0.001];
l = (f(-h)-f(0))./(-h);
r = (f(h)-f(0))./h;
q = (f(h)-f(-h))./(2*h);
fprintf('    h left right mid\n')
fprintf('%5.3f %4g %5g %3g\n',[h;l;r;q])

%% 【07】 J12 第几次求导后消失
p = 1;
for k = 1:4
    p = conv(p,[1 0 2 0]);
end
fprintf('degree %d\n',numel(p)-1)
for k = 1:12
    p = polyder(p);
end
fprintf('D12 %.0f\n',p)
fprintf('D13 %.0f\n',polyder(p))
