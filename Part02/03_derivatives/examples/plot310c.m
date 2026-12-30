%% 【01】 U50　正弦近似的百分误差
deg = -30:0.05:30;
theta = deg2rad(deg);
e = NaN(size(theta));
ok = deg~=0;
e(ok) = 100*abs(theta(ok)./sin(theta(ok))-1);
b = fzero(@(t) t/sin(t)-1.01,deg2rad([10 20]));
boundary = rad2deg([-b b]);
fig = figure;
ax = axes(fig);
plot(ax,deg,e,'Color','#125D96','LineWidth',3)
hold(ax,'on')
plot(ax,[-30 30],[1 1],'--','Color','#BC450F','LineWidth',2)
plot(ax,boundary,[1 1],'kd','MarkerFaceColor','#FFBE33','MarkerSize',13)
plot(ax,0,0,'ko','MarkerSize',12,'MarkerFaceColor','w','LineWidth',2)
style301(ax,'用弧度数代替正弦值的百分误差（横轴为度）','θ','E (%)', ...
    [-34 34],[-0.5 5.6],[-30 -20 -14 -10 0 10 14 20 30],1:5)
fprintf('U50   left = %.6f deg   right = %.6f deg\n',boundary)

%% 【02】 U51　给定的导数图
x = 1:0.01:3;
s = 5-x;
fig = figure;
ax = axes(fig);
plot(ax,x,s,'LineWidth',3,'Color','#125D96')
hold(ax,'on')
plot(ax,[1 2 3],[4 3 2],'ko','MarkerFaceColor','k','MarkerSize',11)
style301(ax,'导数在区间内沿直线下降','x','f ′(x)', ...
    [-0.25 3.45],[-0.3 4.8],[0 0.5 1 1.5 2 2.5 3],1:4)
fprintf('U51   end values = %.0f   %.0f\n',s(1),s(end))
