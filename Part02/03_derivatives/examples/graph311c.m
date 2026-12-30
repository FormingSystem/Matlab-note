%% 【01】 H56　两条支臂上的等高点
x = linspace(-5,5,501);
h = 15-4*cosh(x/4);
z = 4*acosh(1.5)*[-1 1];
ax = axes(figure);
plot(ax,x,h,'LineWidth',4)
hold(ax,'on')
plot(ax,[-5 5],[9 9],'--','LineWidth',3)
plot(ax,[z;z],[0 0;9 9],'k:','LineWidth',2)
plot(ax,z,[9 9],'kd','MarkerFaceColor','#FFBE33','MarkerSize',12)
style301(ax,'拱顶在中心，两侧各有一个九米高的点','x (m)','y (m)', ...
    [-5.5 5.5],[-1 13],-5:5,[0 3 6 9 11])
fprintf('x_m = %.4f %.4f\n',z)

%% 【02】 H58　保持最低点等高
x = linspace(-6,6,401);
a = [5;10;20];
y = 4+a.*(cosh(x./a)-1);
ax = axes(figure);
plot(ax,x,y(1,:),'-',x,y(2,:),'--',x,y(3,:),'-.','LineWidth',4)
colororder(ax,{'#185A9D','#B63A10','#00725D'})
style301(ax,'三条悬链线的最低点都在四米高处','x (m)','y (m)', ...
    [-6.6 6.6],[-0.6 9.5],-6:2:6,0:9)
key = legend(ax,{'a = 5 m','a = 10 m','a = 20 m'}, ...
    'Units','normalized','FontSize',19);
key.Position(1:2) = [0.69 0.27];
fprintf('right_m = %.4f %.4f %.4f\n',y(:,end))

%% 【03】 H62　两条速度曲线与各自的九成位置
t = 0:0.01:4;
k = [0.2;0.8];
V = sqrt(2*9.8./k);
w = sqrt(9.8*k/2);
v = V.*tanh(w*t);
ax = axes(figure);
plot(ax,t,v(1,:),'-',t,v(2,:),'--','LineWidth',4)
hold(ax,'on')
plot(ax,atanh(0.9)./w,0.9*V,'kd','MarkerFaceColor','#FFBE33','MarkerSize',12)
style301(ax,'较早达到自身极限速度的九成，速度却较低','t (s)','v (m/s)', ...
    [-0.4 4.4],[-1 12],0:0.5:4,0:2:10)
key = legend(ax,{'k = 0.2 kg/m','k = 0.8 kg/m'},'Units','normalized','FontSize',19);
key.Position(1:2) = [0.69 0.27];
fprintf('v4_mps = %.4f %.4f\n',v(:,end))

%% 【04】 H66　同一周期的三个增益
x = linspace(-1,1,801);
n = [1;3;9];
y = tanh(n*sinpi(x));
ax = axes(figure);
plot(ax,x,y(1,:),'-',x,y(2,:),'--',x,y(3,:),'-.','LineWidth',4)
colororder(ax,{'#185A9D','#B63A10','#00725D'})
style301(ax,'增益提高时，零点不动，过零处更陡','x','y', ...
    [-1.1 1.1],[-1.45 1.45],-1:0.25:1,-1:0.5:1)
legend(ax,{'n = 1','n = 3','n = 9'},'Location','northwest','FontSize',19)
fprintf('peak = %.8f %.8f %.8f\n',tanh(n))
