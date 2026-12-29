%% 【01】 辨认四种基本图像
fig = figure;
x = -2:0.005:2;
z = x;
z(z==0) = NaN;
Y = [2.^x; x.^2; 2*x+1; 1./z];
letters = ["A" "B" "C" "D"];
for j = 1:4
    ax = axes(fig);
    plot(ax,x,Y(j,:),Color='#1463A0',LineWidth=3.5)
    style901(ax,letters(j),'x','y',[-2.4 2.4],[-5.5 6.2],-2:2,-4:2:4)
    ax.Position = [0.05+0.5*mod(j-1,2) 0.545-0.49*(j>2) 0.39 0.36];
    ax.Title.Position = [0.5 1.155 0];
    if j>=3
        ax.XTickLabel = {'','','','1','2'};
        text(ax,[-2 -1],[0.85 0.85],{'−2','−1'},FontSize=20, ...
            HorizontalAlignment='center')
    end
    if j==4
        ax.YTickLabel = {'','','','2','4'};
        ax.YLabel.Position = [0.45 6.2 0];
        text(ax,[0.08 0.08],[-4 -2],{'−4','−2'},FontSize=20)
    end
end
k = ismember(x,[-2 -1 1 2]);
fprintf('%2d  %4.2f  %.2f  %5.2f  %5.2f\n',[x(k);Y(:,k)])

%% 【02】 连接四个给定点
fig = figure;
ax = axes(fig);
x = [-3 -1 1 3];
y = [1 3 -1 1];
plot(ax,x,y,'-o',Color='#1463A0',LineWidth=3.5, ...
    MarkerFaceColor='#1463A0',MarkerSize=12)
style901(ax,'连接四个给定点','x','f(x)',[-3.4 3.4],[-1.6 3.6],-3:3,-1:3)
ax.GridAlpha = 0.15;
fprintf('%2d  %2d\n',[x;y])

%% 【03】 对照变换前后的折线
fig = figure;
ax = axes(fig);
x = [-3 -1 1 3];
y = [1 3 -1 1];
u = x+1;
v = 2-y;
p = plot(ax,x,y,'--o',u,v,'-s',LineWidth=3.5,MarkerSize=12);
colororder(ax,{'#1463A0','#B94A0C'})
p(1).MarkerFaceColor = p(1).Color;
p(2).MarkerFaceColor = p(2).Color;
style901(ax,'横坐标加 1，纵坐标用 2 减去原值','x','y', ...
    [-3.5 4.5],[-1.8 4.2],-3:4,-1:3)
legend(ax,{'原折线 f(x)','变换后 g(x)'},Location='northwest', ...
    Orientation='horizontal',FontSize=21)
fprintf('%2d  %2d  %2d  %2d\n',[x;y;u;v])

%% 【04】 用第 4 秒的留出读数检验预测
fig = figure;
ax = axes(fig);
t = 0:0.01:4;
a = @(s) 11-2*s;
b = @(s) 3+8*0.5.^(s/2);
p = plot(ax,t,a(t),'--',t,b(t),'-',LineWidth=3.5);
colororder(ax,{'#1463A0','#007965'})
hold(ax,'on')
d = plot(ax,[0 2],[11 7],'ko',MarkerFaceColor='k',MarkerSize=10);
e = plot(ax,4,5.2,'d',Color='#B94A0C',LineWidth=2,MarkerSize=10);
hold(ax,'off')
style901(ax,'用第 4 秒的留出读数检验预测','t (s)','电压 (V)', ...
    [-0.4 4.4],[-1.5 13],0:4,[0 2 3 5 7 9 11])
legend(ax,[p(1) p(2) d e],{'直线','指数','拟合点','留出读数'}, ...
    Position=[0.20 0.23 0.24 0.12],NumColumns=2,FontSize=21)
zoomAx = axes(fig,Position=[0.61 0.59 0.24 0.20]);
plot(zoomAx,t,b(t),'-',4,5.2,'d',LineWidth=3,MarkerSize=12)
colororder(zoomAx,{'#007965','#B94A0C'})
set(zoomAx,XLim=[3.8 4.05],YLim=[4.9 5.3],XTick=[3.8 4],YTick=[5 5.2], ...
    FontName='Microsoft YaHei',FontSize=18,LineWidth=1.5)
title(zoomAx,'局部放大（秒，伏）')
grid(zoomAx,'on')
q = [0 2 4];
fprintf('%d  %2d  %2d  %4.1f\n',[q;a(q);b(q);11 7 5.2])

%% 【05】 到达门限与首次超过门限
fig = figure;
ax = axes(fig);
U = @(t) 12./(1+4*2.^(-t));
t = 0:0.01:5;
s = 0:0.5:5;
v = U(s);
k = find(v>8,1);
p = plot(ax,t,U(t),'-',[0 5],[8 8],'--',[0 5],[12 12],':',LineWidth=3.5);
colororder(ax,{'#1463A0','#B94A0C','#67717A'})
hold(ax,'on')
d = plot(ax,s,v,'o',Color='#1463A0',MarkerSize=10,MarkerFaceColor='#1463A0');
e = plot(ax,s(k),v(k),'s',MarkerSize=19,Color='#B94A0C',LineWidth=3);
hold(ax,'off')
style901(ax,'到达 8 V 与首次超过 8 V','t (s)','电压 (V)', ...
    [-0.43 5.36],[-1.5 14.6],0:0.5:5,0:2:12)
legend(ax,[p(1) d p(2) p(3) e],{'连续模型','采样','门限','上界','首超采样'}, ...
    Location='north',Orientation='horizontal',FontSize=21)
j = k-1:k;
fprintf('%d  %.1f  %.6f  %d\n',[j;s(j);v(j);v(j)>8])
