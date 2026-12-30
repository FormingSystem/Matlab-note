%% 【01】 无符号读数先转换再作差
raw = uint8(3);
a = 4;
bad = double(raw-a);
good = double(raw)-a;
fprintf('cast after  = %+.0f\n',bad)
fprintf('cast before = %+.0f\n',good)

%% 【02】 同一摆角下的两次经过
theta = deg2rad(5);
v = [0.2 -0.2];
g = 9.81;
acc = -g*sin(theta);
fprintf('v_m/s   a_m/s^2\n')
fprintf('%+.1f    %+.6f\n',[v;acc acc])

%% 【03】 负数处的实立方根微分
x = -8;
dx = 1;
n = 1/3;
p = n.*x.^(n-1).*dx;
u = nthroot(x,3);
dy = dx/(3*u^2);
fprintf('imag(power) = %+.6f\n',imag(p))
fprintf('real dy     = %.8f\n',dy)
