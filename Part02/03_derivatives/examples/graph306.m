%% 【01】 商的对数与导数
x = 1.25:0.005:10;
y = log((x+2)./sqrt(x-1));
d = 1./(x+2)-0.5./(x-1);
ax = axes(figure);
plot(ax,x,y,'-',x,d,'--','LineWidth',3)
hold(ax,'on')
plot(ax,[4 4],[log(6/sqrt(3)) 0],'ko', ...
    'MarkerFaceColor','k','MarkerSize',10,'LineWidth',2)
style301(ax,'在同一个横坐标上读函数值和斜率','x','y', ...
    [-0.7 11],[-2 2.5],0:2:10,-2:1:2)
legend(ax,{'函数值','导数'},'Location','southeast','FontSize',21)
fprintf('x = 4   y = %.5f   slope = 0\n',y(x==4))

%% 【02】 对绝对值取对数
t = 0.25:0.005:4;
x = [-fliplr(t) NaN t];
ax = axes(figure);
plot(ax,x,log(abs(x)),'-',x,1./x,'--','LineWidth',3)
style301(ax,'左右两段分开画，不跨过零连线','x','y', ...
    [-4.5 4.5],[-4.4 4.4],-4:4,-4:4)
legend(ax,{'ln|x|','1/x'},'Location','northwest','FontSize',21)
fprintf('nearest |x| = %.2f   breaks = %d\n',min(t),nnz(isnan(x)))

%% 【03】 底数为 x，指数为两倍 x
c = exp(-1);
x = sort([0.1:0.002:1.2 c]);
y = x.^(2*x);
d = 2*y.*(log(x)+1);
ax = axes(figure);
plot(ax,x,y,'-',x,d,'--','LineWidth',3)
hold(ax,'on')
plot(ax,[c c],[c^(2*c) 0],'ko','MarkerFaceColor','k', ...
    'MarkerSize',10,'LineWidth',2)
style301(ax,'指数也在变，最低点在哪里','x','y', ...
    [-0.1 1.3],[-2 4],0:0.2:1.2,-2:4)
legend(ax,{'函数值','导数'},'Location','north','FontSize',21)
fprintf('x = %.5f   y = %.5f   slope = %.5f\n',c,y(x==c),d(x==c))

%% 【04】 趋于自然常数的幂
h = [-0.6:0.001:-0.001 NaN 0.001:0.001:1];
y = exp(log1p(h)./h);
ax = axes(figure);
plot(ax,h,y,'LineWidth',3)
hold(ax,'on')
plot(ax,[-0.6 1],exp(1)*[1 1],'--','LineWidth',2)
plot(ax,0,exp(1),'ko','MarkerFaceColor','w','MarkerSize',12,'LineWidth',2)
style301(ax,'两侧都靠近同一个高度，原式在零处无值','h','y', ...
    [-0.7 1.1],[-0.3 5],(-3:5)/5,0:5)
legend(ax,{'幂的值','极限高度'},'Location','northeast','FontSize',21)
fprintf('left = %.6f   right = %.6f\n',y(600),y(602))

%% 【05】 反正切与导数
x = -6:0.01:6;
y = atan(x);
d = 1./(1+x.^2);
ax = axes(figure);
plot(ax,x,y,'-',x,d,'--','LineWidth',3)
style301(ax,'横坐标离零越远，斜率越小','x','y', ...
    [-6.5 6.5],[-2 2],-6:2:6,-2:0.5:2)
legend(ax,{'atan(x)','导数'},'Location','northwest','FontSize',21)
fprintf('x = 6   rad = %.6f   slope = %.6f\n',y(end),d(end))

%% 【06】 两种反正割的负支
x = -4:0.002:-1;
a = asec(x);
b = 2*pi-a;
ax = axes(figure);
plot(ax,x,a,'-',x,b,'--','LineWidth',3)
style301(ax,'余弦相同，负支上的斜率方向相反','x','y', ...
    [-4.3 0.6],[-0.3 5.8],-4:0,0:5)
legend(ax,{'MATLAB 主值','第三象限取支'}, ...
    'Location','west','FontSize',21)
fprintf('x = -2   a = %.6f   b = %.6f\n',a(x==-2),b(x==-2))

%% 【07】 反余切的两种角度选择
x = [-3:0.005:-0.005 NaN 0:0.005:3];
a = acot(x);
u = -3:0.005:3;
b = pi/2-atan(u);
ax = axes(figure);
plot(ax,x,a,'-',u,b,'--','LineWidth',3)
hold(ax,'on')
plot(ax,0,-pi/2,'ko','MarkerSize',12,'MarkerFaceColor','w','LineWidth',2)
plot(ax,0,pi/2,'ko','MarkerSize',12,'MarkerFaceColor','k')
style301(ax,'反余切在零处的取值与左极限','x','y', ...
    [-3.4 3.4],[-2 3.4],-3:3,-2:3)
legend(ax,{'acot(x)','π/2 − atan(x)'},'Location','northeast','FontSize',21)
fprintf('jump between limits = %.6f\n',pi)

%% 【08】 T2　两种峰顶
x = -0.9:0.001:0.9;
a = asin(1-x.^2);
b = asin(1-x.^4);
ax = axes(figure);
plot(ax,x,a,'-',x,b,'--','LineWidth',3)
style301(ax,'相同的峰值，一条有尖角，一条有水平切线','x','y', ...
    [-1 1],[-0.15 2.1],(-4:4)/5,0:0.5:2)
legend(ax,{'n = 2','n = 4'},'Location','northwest','FontSize',21)
fprintf('x = 0   n2 = %.6f   n4 = %.6f\n',a(x==0),b(x==0))
