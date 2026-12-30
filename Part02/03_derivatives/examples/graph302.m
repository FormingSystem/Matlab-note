%% 【01】 一次增量添了哪三块面积
fig = figure;
ax = axes(fig);
boxes = [0 0 2 4;2 0 0.5 4;0 4 2 2.25;2 4 0.5 2.25];
colors = {'#EDF2F8','#A4DCDE','#FFDBAD','#DFCAEF'};
hold(ax,'on')
for j = 1:4
    rectangle(ax,'Position',boxes(j,:),'FaceColor',colors{j}, ...
        'EdgeColor','#33465A','LineWidth',2)
end
style301(ax,'从 2 × 4 变到 2.5 × 6.25','u','v', ...
    [-0.35 3.1],[-1 7.3],[0 1 2 2.5],[0 2 4 6.25])
labels = {'原面积 8','A = 2','B = 4.5','C = 1.125'};
centers = boxes(:,1:2)+boxes(:,3:4)/2;
for j = 1:4
    text(ax,centers(j,1),centers(j,2),labels{j}, ...
        'HorizontalAlignment','center','FontSize',20)
end
fprintf('areas %.3f %.3f %.3f %.3f\n',boxes(:,3).*boxes(:,4))

%% 【02】 从导数的符号读出升降
fig = figure;
ax = axes(fig);
x = -4:0.01:0.5;
y = (2*x+1).*exp(x);
d = (2*x+3).*exp(x);
plot(ax,x,y,'-',x,d,'--','LineWidth',4)
hold(ax,'on')
plot(ax,[-1.5 -1.5],[-2*exp(-1.5) 0],'ko:', ...
    'LineWidth',2,'MarkerFaceColor','k','MarkerSize',8)
colororder(ax,{'#185A9D','#BB420C'})
style301(ax,'导数过零时，原曲线在何处','x','y', ...
    [-4.2 0.6],[-0.8 1.6],-4:0.5:0.5,-0.5:0.5:1.5)
legend(ax,{'函数值','一阶导数','同一横坐标'},'Location','northwest','FontSize',19)
fprintf('x = -1.5   y = %.6f   slope = 0\n',-2*exp(-1.5))

%% 【03】 商及其导数在同一位置断开
fig = figure;
ax = axes(fig);
x = [-4:0.01:0.99 NaN 1.01:0.01:6];
y = (x.^2+1)./(x-1);
d = (x.^2-2*x-1)./(x-1).^2;
plot(ax,x,y,'-',x,d,'--','LineWidth',4)
hold(ax,'on')
plot(ax,[1 1],[-8 9],'k:','LineWidth',2)
colororder(ax,{'#185A9D','#BB420C'})
style301(ax,'分母在 x = 1 处为零','x','y', ...
    [-4.5 6.6],[-8 9],-4:6,-8:2:8)
legend(ax,{'原商','商的导数','渐近线'},'Location','northwest','FontSize',19)
fprintf('left and right of break: %.2f %.2f\n',x(find(isnan(x))+[-1 1]))

%% 【04】 曲线越过水平切线
fig = figure;
ax = axes(fig);
x = -2.5:0.01:2;
y = exp(x)./(x.^2+2*x+2);
plot(ax,x,y,'-',x,0.5+zeros(size(x)),'--','LineWidth',4)
hold(ax,'on')
plot(ax,0,0.5,'ko','MarkerSize',11,'MarkerFaceColor','k')
colororder(ax,{'#185A9D','#BB420C'})
style301(ax,'切点两侧的函数值','x','y', ...
    [-2.7 2.3],[-0.1 0.95],-2.5:0.5:2,0:0.2:0.8)
legend(ax,{'原商','水平切线','切点'},'Location','northwest','FontSize',19)
fprintf('at x = -1, 0, 1: %.5f %.5f %.5f\n',y(ismember(x,[-1 0 1])))

%% 【05】 原商与导数各缺少一个点
fig = figure;
ax = axes(fig);
x = [-1:0.01:0.99 NaN 1.01:0.01:3];
y = (x.^2-1)./(x-1);
d = (x.^2-2*x+1)./(x-1).^2;
plot(ax,x,y,'-',x,d,'--','LineWidth',4)
hold(ax,'on')
plot(ax,[1 1],[2 1],'ko','MarkerSize',14, ...
    'MarkerFaceColor','w','LineWidth',3)
colororder(ax,{'#185A9D','#BB420C'})
style301(ax,'约分后仍要排除 x = 1','x','y', ...
    [-1.3 3.4],[-0.5 4.5],-1:0.5:3,0:4)
legend(ax,{'原商','商的导数','排除的位置'},'Location','northwest','FontSize',19)
fprintf('holes in each curve: %d %d\n',sum(isnan(y)),sum(isnan(d)))
