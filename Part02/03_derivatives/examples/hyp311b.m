%% 【01】 H35～H38　内层和外层的平方
x = -0.5;
h = 1e-5;
f = @(t) [cosh(1-2*t); exp(-t)*cosh(t); ...
          sinh(1-t^2); sinh(2*t)^2];
d = [-2*sinh(1-2*x); -exp(-2*x); ...
     -2*x*cosh(1-x^2); 2*sinh(4*x)];
q = (f(x+h)-f(x-h))/(2*h);
fprintf(' id   formula   central\n')
fprintf('H%02d %+9.5f %+9.5f\n', ...
    [35:38; d.'; q.'])

%% 【02】 H39～H40　交换内外层
x = 0.25;
h = 1e-5;
f = @(t) [sinh(log(2*t)); log(sinh(2*t))];
d = [1+1/(4*x^2); 2*coth(2*x)];
q = (f(x+h)-f(x-h))/(2*h);
fprintf(' id   formula   central\n')
fprintf('H%02d %+9.5f %+9.5f\n', ...
    [39:40; d.'; q.'])

%% 【03】 H41～H43　检查内层导数的符号
x = 0.5;
h = 1e-5;
f = @(t) [tanh(sqrt(4*t-1)); ...
          exp(tanh(1-2*t)); sech(2*t)*tanh(2*t)];
u = sqrt(4*x-1);
v = 1-2*x;
d = [2*sech(u)^2/u; -2*exp(tanh(v))*sech(v)^2; ...
     2*sech(2*x)*(1-2*tanh(2*x)^2)];
q = (f(x+h)-f(x-h))/(2*h);
fprintf(' id   formula   central\n')
fprintf('H%02d %+9.5f %+9.5f\n', ...
    [41:43; d.'; q.'])

%% 【04】 H44～H46　复合与商的斜率
x = -0.4;
h = 1e-5;
f = @(t) [sech(tanh(2*t)); coth(sqrt(4+t^2)); ...
          (2+sinh(t))/(2-sinh(t))];
v = tanh(2*x);
u = sqrt(4+x^2);
d = [-2*sech(v)*tanh(v)*sech(2*x)^2; ...
     -x*csch(u)^2/u; 4*cosh(x)/(2-sinh(x))^2];
q = (f(x+h)-f(x-h))/(2*h);
fprintf(' id   formula   central\n')
fprintf('H%02d %+9.5f %+9.5f\n', ...
    [44:46; d.'; q.'])

%% 【05】 H47～H48　同一位置的两个斜率
x = -0.5;
h = 1e-5;
f = @(t) [asinh(1-3*t); atanh(2*t^2)];
d = [-3/sqrt(1+(1-3*x)^2); 4*x/(1-4*x^4)];
q = (f(x+h)-f(x-h))/(2*h);
fprintf(' id   formula   central\n')
fprintf('H%02d %+9.5f %+9.5f\n', ...
    [47:48; d.'; q.'])

%% 【06】 H49～H51　负半轴上的符号
x = [-0.5 0.5];
h = 1e-5;
f = @(t) [acosh(sec(2*t)); asech(cos(t)); ...
          acosh(sqrt(1+4*t.^2))];
d = sign(x).*[2*sec(2*x); sec(x); ...
               2./sqrt(1+4*x.^2)];
q = (f(x+h)-f(x-h))/(2*h);
fprintf(' id      left     right  ok\n')
fprintf('H%02d %+9.5f %+9.5f   %d\n', ...
    [49:51; d.'; all(abs(q-d)<1e-7,2).'])

%% 【07】 H52～H53　两项抵消后的导数
x = 0.25;
h = 1e-5;
f = @(t) [t*atanh(2*t)+log(1-4*t^2)/4; ...
          t*asinh(t/2)-sqrt(4+t^2)];
d = [atanh(2*x); asinh(x/2)];
q = (f(x+h)-f(x-h))/(2*h);
fprintf(' id   formula   central\n')
fprintf('H%02d %+9.5f %+9.5f\n', ...
    [52:53; d.'; q.'])

%% 【08】 H54～H55　原式与化简式
x = 0.25;
h = 1e-5;
r = @(t) (1+tanh(3*t))/(1-tanh(3*t));
f = @(t) [r(t)^(1/6); atan(tanh(2*t))];
d = [exp(x); 2*sech(4*x)];
q = (f(x+h)-f(x-h))/(2*h);
fprintf(' id   formula   central\n')
fprintf('H%02d %+9.5f %+9.5f\n', ...
    [54:55; d.'; q.'])
fprintf('tanh(30) = %.17g\n',tanh(30))
fprintf('root     = %.5f\n',r(10)^(1/6))
fprintf('exp(10)  = %.5f\n',exp(10))
