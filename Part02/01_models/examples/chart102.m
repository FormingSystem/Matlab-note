%% 【01】 先看四个电流下的温升
fig = figure;
ax = axes(fig);
I = [1 2 3 4];
d = [2 9 18 32];
plot(ax,I,d,'o',Color='#104E7A',MarkerFaceColor='#1678AB',MarkerSize=15)
style901(ax,'模拟记录中，电流每增加 1 A，温升增加多少？', ...
    'I (A)','温升 (°C)',[-0.22 4.35],[-3 40],0:4,0:5:35)
disp([I.' d.'])

%% 【02】 用首尾两点和全部四点确定直线
fig = figure;
ax = axes(fig);
I = [1 2 3 4];
d = [2 9 18 32];
m = (d(end)-d(1))/(I(end)-I(1));
p = [m d(1)-m*I(1)];
r = polyfit(I,d,1);
a = plot(ax,I,polyval(p,I),'--',Color='#B94A0C',LineWidth=3);
hold(ax,'on')
b = plot(ax,I,polyval(r,I),Color='#1463A0',LineWidth=3);
c = plot(ax,I,d,'ko',MarkerFaceColor='k',MarkerSize=12);
hold(ax,'off')
style901(ax,'过首尾两点的直线和四点拟合的直线', ...
    'I (A)','温升 (°C)',[-0.22 4.35],[-3 40],0:4,0:5:35)
legend(ax,[c a b],{'模拟记录','首尾直线','拟合直线'}, ...
    Location='north',Orientation='horizontal',FontSize=20)
disp([I.' d.' polyval(p,I).' polyval(r,I).'])

%% 【03】 小车何时到达终点
fig = figure;
ax = axes(fig);
t = [0 1 2];
d = [18 16 10];
p = polyfit(t,d,2);
s = roots(p);
arrival = s(imag(s)==0 & real(s)>=0 & real(s)<=4);
a = fplot(ax,@(x) polyval(p,x),[0 3],Color='#1463A0',LineWidth=3);
hold(ax,'on')
b = plot(ax,t,d,'ko',MarkerFaceColor='k',MarkerSize=12);
c = plot(ax,arrival,0,'d',Color='#B94A0C',MarkerFaceColor='#B94A0C',MarkerSize=15);
text(ax,arrival-0.06,3.5,sprintf('%.1f s',arrival), ...
    Color=c.Color,FontSize=22,HorizontalAlignment='right')
hold(ax,'off')
style901(ax,'到达终点时，剩余距离为零', ...
    't (s)','剩余距离 (m)',[-0.24 3.24],[-2 22],0:0.5:3,0:5:20)
legend(ax,[b a c],{'模拟记录','二次模型','预测到达'}, ...
    Location='north',Orientation='horizontal',FontSize=20)
disp(arrival)

%% 【04】 正整幂的奇偶与大小
fig = figure;
ax = axes(fig);
x = -1.2:0.005:1.2;
plot(ax,x,x.^2,'-',x,x.^3,'--',x,x.^4,'-.',LineWidth=3.5)
colororder(ax,{'#1463A0','#B94A0C','#13816F'})
style901(ax,'二次、三次和四次幂在同一区间的图像','x','y', ...
    [-1.4 1.4],[-1.95 2.4],-1:0.5:1,-1.5:0.5:2)
xticklabels(ax,{'−1','','','0.5','1'})
text(ax,-0.5,-0.32,'−0.5',HorizontalAlignment='center',FontSize=20)
legend(ax,{'x^2','x^3','x^4'},Location='southeast',FontSize=22)
q = [-0.5 0.5 1.2];
fprintf('%4.1f  %.4f  %7.4f  %.4f\n',[q;q.^2;q.^3;q.^4])

%% 【05】 倒数与平方反比
fig = figure;
ax = axes(fig);
r = 0.1:0.005:2;
x = [-flip(r) NaN r];
plot(ax,x,1./x,'-',x,1./x.^2,'--',LineWidth=3.5)
style901(ax,'在原点两侧分别画出倒数与平方反比曲线','x','y', ...
    [-2.35 2.35],[-2.8 2.8],-2:2,-2:2)
legend(ax,{'1/x','1/x^2'},Location='northeast',FontSize=22)
q = [-2 -1 1 2];
fprintf('%2d  %5.2f  %.2f\n',[q;1./q;1./q.^2])

%% 【06】 用留出的温升检验两个模型
fig = figure;
ax = axes(fig);
I = [1 2 3 4];
d = [2 9 18 32];
p = polyfit(I,d,1);
k = sum(I.^2.*d)/sum(I.^4);
q = 2.5;
test = 12.6;
a = fplot(ax,@(x) polyval(p,x),[0 4],'--',Color='#B94A0C',LineWidth=3);
hold(ax,'on')
b = fplot(ax,@(x) k*x.^2,[0 4],Color='#1463A0',LineWidth=3);
c = plot(ax,I,d,'ko',MarkerFaceColor='k',MarkerSize=12);
e = plot(ax,q,test,'d',Color='#007965',MarkerFaceColor='#19AD8D',MarkerSize=16);
hold(ax,'off')
style901(ax,'同一组模拟温升，另留 2.5 A 处的读数作检验', ...
    'I (A)','温升 (°C)',[-0.36 4.35],[-12 41],[0 1 2 2.5 3 4],[-10 0:5:35])
legend(ax,[c e a b],{'拟合用的记录','留出的记录','直线','平方律'}, ...
    Location='north',Orientation='horizontal',FontSize=20)
disp([q test polyval(p,q) k*q^2])

%% 【07】 一周内的正弦与余弦
fig = figure;
ax = axes(fig);
x = linspace(0,2*pi,401);
plot(ax,x,sin(x),'-',x,cos(x),'--',LineWidth=3.5)
style901(ax,'正弦与余弦经过 2π 弧度回到起点的高度','x (rad)','y', ...
    [-0.5 6.9],[-1.3 1.5],(0:4)*pi/2,-1:0.5:1)
xticklabels(ax,{'','','','',''})
text(ax,(1:4)*pi/2+[-0.1 -0.1 0.14 0.1],-0.22*ones(1,4), ...
    {'π/2','π','3π/2','2π'},HorizontalAlignment='center',FontSize=20)
legend(ax,{'sin(x)','cos(x)'},Location='north',Orientation='horizontal',FontSize=21)
q = (0:4)*pi/2;
fprintf('%.4f  %5.2f  %5.2f\n',[q;sin(q);cos(q)])

%% 【08】 正切的分支与渐近线
fig = figure;
ax = axes(fig);
b = pi/2;
x = [linspace(-pi,-b-0.01,401) NaN ...
    linspace(-b+0.01,b-0.01,801) NaN linspace(b+0.01,pi,401)];
a = plot(ax,x,tan(x),Color='#1463A0',LineWidth=3.5);
s = xline(ax,[-b b],'--',Color='#B94A0C',LineWidth=2.5);
style901(ax,'正切曲线在两条竖直渐近线处断开','x (rad)','y', ...
    [-3.55 3.55],[-4.6 4.6],(-2:2)*b,-4:4)
xticklabels(ax,{'−π','','','','π'})
text(ax,[-b b]-0.06,[-0.5 -0.5],{'−π/2','π/2'}, ...
    HorizontalAlignment='right',FontSize=20)
legend(ax,[a s(1)],{'tan(x)','渐近线'},Location='northwest',FontSize=21)
q = b+[-0.25 0.25];
fprintf('%.4f  %7.3f\n',[q;tan(q)])

%% 【09】 指数增长、衰减与对数
fig = figure;
ax = axes(fig);
x = -2:0.01:3;
u = 0.05:0.01:3;
plot(ax,x,2.^x,'-',x,0.5.^x,'--',u,log2(u),'-.',LineWidth=3.5)
colororder(ax,{'#1463A0','#B94A0C','#13816F'})
style901(ax,'两个指数函数与以 2 为底的对数函数','x','y', ...
    [-2.3 3.35],[-3.5 8.8],-2:3,-2:2:8)
legend(ax,{'2^x','(0.5)^x','log_2(x)'},Location='northwest',FontSize=21)
q = [0.5 1 2];
fprintf('%.1f  %.4f  %.4f  %2d\n',[q;2.^q;0.5.^q;log2(q)])
