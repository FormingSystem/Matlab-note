%% 【01】 两条零等值线和待细看的区域
fig = figure;
ax = axes(fig);
[X,Y] = meshgrid(-10:0.02:4);
A = Y.^2-2*X.^2.*(X+8);
B = (Y+1).^2.*(Y+9)-X.^2;
contour(ax,X,Y,A,[0 0],'-','LineColor','#125D96','LineWidth',3)
hold(ax,'on')
contour(ax,X,Y,A-2*B,[0 0],'--','LineColor','#B74110','LineWidth',3)
rectangle(ax,'Position',[-0.4 -1.18 0.8 0.36],'LineWidth',1.8)
style301(ax,'两条零等值线在几处相交？','x','y', ...
    [-10 4],[-10 4],-9:3:3,-9:3:3)
legend(ax,{'c = 0','c = 2'},'Position',[0.78 0.46 0.16 0.16],'FontSize',21)
fprintf('rows = %d   columns = %d\n',size(A))

%% 【02】 在小矩形内重新取样
fig = figure('WindowStyle','normal','Color','w','Position',[40 40 1280 720], ...
    'PaperUnits','inches','PaperPosition',[0 0 16 9]);
ax = axes(fig,'Position',[0.115 0.145 0.66 0.71]);
[X,Y] = meshgrid(-0.4:0.001:0.4,-1.18:0.001:-0.82);
A = Y.^2-2*X.^2.*(X+8);
B = (Y+1).^2.*(Y+9)-X.^2;
contour(ax,X,Y,A,[0 0],'-','LineColor','#125D96','LineWidth',3)
hold(ax,'on')
contour(ax,X,Y,A-2*B,[0 0],'--','LineColor','#B74110','LineWidth',3)
set(ax,'FontName','Microsoft YaHei','FontSize',19,'LineWidth',1.5, ...
    'XLim',[-0.4 0.4],'YLim',[-1.18 -0.82], ...
    'XTick',-0.4:0.1:0.4,'YTick',-1.15:0.05:-0.85)
grid(ax,'on')
xlabel(ax,'x')
ylabel(ax,'y','Rotation',0)
title(ax,'缩小取样范围后，左、右各有两个交点','FontSize',25)
legend(ax,{'c = 0','c = 2'},'Position',[0.805 0.46 0.16 0.16],'FontSize',21)
fprintf('rows = %d   columns = %d\n',size(A))

%% 【03】 保持原来的范围，增画两条曲线
fig = figure;
ax = axes(fig);
[X,Y] = meshgrid(-10:0.02:4);
A = Y.^2-2*X.^2.*(X+8);
B = (Y+1).^2.*(Y+9)-X.^2;
C = [0 2 5 10];
lines = {'-','--','-.',':'};
colors = {'#125D96','#B74110','#04755D','#732E98'};
hold(ax,'on')
for j = 1:numel(C)
    F = A-C(j)*B;
    contour(ax,X,Y,F,[0 0],lines{j},'LineColor',colors{j},'LineWidth',3)
end
style301(ax,'在原范围内叠画四条成员曲线','x','y', ...
    [-10 4],[-10 4],-9:3:3,-9:3:3)
legend(ax,compose("c = %g",C),'Position',[0.78 0.38 0.17 0.32],'FontSize',21)
fprintf('parameters = %d   grid = %d by %d\n',numel(C),size(A))

%% 【04】 在同一交点附近叠画四条曲线
fig = figure('WindowStyle','normal','Color','w','Position',[40 40 1280 720], ...
    'PaperUnits','inches','PaperPosition',[0 0 16 9]);
ax = axes(fig,'Position',[0.115 0.145 0.66 0.71]);
[X,Y] = meshgrid(0.20:0.0002:0.34,-1.16:0.0002:-1.03);
A = Y.^2-2*X.^2.*(X+8);
B = (Y+1).^2.*(Y+9)-X.^2;
C = [0 2 5 10];
lines = {'-','--','-.',':'};
colors = {'#125D96','#B74110','#04755D','#732E98'};
hold(ax,'on')
for j = 1:4
    F = A-C(j)*B;
    contour(ax,X,Y,F,[0 0],lines{j},'LineColor',colors{j},'LineWidth',3.5)
end
set(ax,'FontName','Microsoft YaHei','FontSize',19,'LineWidth',1.5, ...
    'XLim',[0.20 0.34],'YLim',[-1.16 -1.03], ...
    'XTick',0.20:0.02:0.34,'YTick',-1.16:0.02:-1.04,'Box','on')
grid(ax,'on')
xlabel(ax,'x')
ylabel(ax,'y','Rotation',0)
title(ax,'四条曲线在右下交点附近的走向','FontSize',25)
legend(ax,compose("c = %g",C),'Position',[0.805 0.36 0.16 0.30],'FontSize',21)
fprintf('c = %g   %g   %g   %g\n',C)

%% 【05】 固定视窗比较四个参数
fig = figure;
[X,Y] = meshgrid(-3.4:0.01:3.4);
C = [1 0 -1/4 -4];
for j = 1:4
    ax = axes(fig);
    c = C(j);
    F = X.^2+Y.^2+c*X.^2.*Y.^2-1;
    contour(ax,X,Y,F,[0 0],'LineWidth',3,'LineColor','#125D96')
    style301(ax,replace(sprintf('c = %g',c),'-','−'),'x','y', ...
        [-3.4 3.4],[-3.4 3.4],-2:2:2,-2:2:2)
    ax.Position = [0.18+0.43*mod(j-1,2) 0.07+0.49*(j<=2) 0.18 0.32];
    ax.Title.FontSize = 22;
    ax.Title.Position = [0.5 1.16 0];
    ax.XLabel.Position = [4.3 0 0];
    ax.YLabel.Position = [0.92 3.55 0];
end
fprintf('c = %g   %g   %g   %g\n',C)

%% 【06】 网格连线与两对直线
fig = figure;
ax = axes(fig);
[X,Y] = meshgrid(-1.5:0.2:1.5);
F = X.^2+Y.^2-X.^2.*Y.^2-1;
contour(ax,X,Y,F,[0 0],'LineWidth',3,'LineColor','#B74110')
style301(ax,'网格步长为 0.2','x','y',[-1.5 1.5],[-1.5 1.5],-1:1,-1:1)
ax.Position = [0.06 0.12 0.37 0.70];
ax = axes(fig);
d = [-1.5 1.5];
hold(ax,'on')
for t = [-1 1]
    plot(ax,d,[t t],'Color','#125D96','LineWidth',3)
    plot(ax,[t t],d,'Color','#125D96','LineWidth',3)
end
style301(ax,'由因式分解画出的四条直线','x','y', ...
    [-1.5 1.5],[-1.5 1.5],-1:1,-1:1)
ax.Position = [0.56 0.12 0.37 0.70];
fprintf('nearest grid distance to (1,1) = %.6f\n',min(hypot(X-1,Y-1),[],'all'))

%% 【07】 T1　相距很近的两个公共点
fig = figure;
ax = axes(fig);
[X,Y] = meshgrid(-0.04:0.0002:0.14,-0.005:0.00005:0.015);
A = Y-X.^2;
B = Y-0.1*X;
contour(ax,X,Y,A,[0 0],'-','LineColor','#125D96','LineWidth',3)
hold(ax,'on')
contour(ax,X,Y,A-2*B,[0 0],'--','LineColor','#B74110','LineWidth',3)
plot(ax,[0 0.1],[0 0.01],'ko','MarkerFaceColor','k','MarkerSize',9)
style301(ax,'两条抛物线的交点','x','y', ...
    [-0.04 0.14],[-0.005 0.015],-0.02:0.02:0.12,-0.004:0.004:0.012)
ax.Position = [0.12 0.12 0.62 0.72];
legend(ax,{'c = 0','c = 2','公共点'},'Position',[0.80 0.36 0.16 0.25],'FontSize',20)
fprintf('rows = %d   columns = %d\n',size(A))

%% 【08】 T2　横纵坐标都取 −3 到 3
fig = figure;
L = 3;
[X,Y] = meshgrid(-L:0.01:L);
C = [-1/16 -1/4 -1];
labels = {'c = −1/16','c = −1/4','c = −1'};
for j = 1:3
    ax = axes(fig);
    c = C(j);
    if c == -1/4
        hold(ax,'on')
        for t = [-2 2]
            plot(ax,[-L L],[t t],'LineWidth',3,'Color','#125D96')
            plot(ax,[t t],[-L L],'LineWidth',3,'Color','#125D96')
        end
    else
        F = X.^2+Y.^2+c*X.^2.*Y.^2-4;
        contour(ax,X,Y,F,[0 0],'LineWidth',3,'LineColor','#125D96')
    end
    style301(ax,labels{j},'x','y',[-L L],[-L L],-2:2,-2:2)
    ax.Position = [0.042+(j-1)/3 0.25 0.24 0.43];
    ax.Title.Position = [0.5 1.16 0];
    ax.XLabel.Position = [1.20*L 0 0];
    ax.YLabel.Position = [0.49*L L 0];
end
annotation(fig,'textbox',[0 0.84 1 0.09],'String','固定步长 0.01，横纵坐标从 −3 到 3', ...
    'HorizontalAlignment','center','FontSize',26,'FontWeight','bold','EdgeColor','none')
annotation(fig,'textbox',[0 0.03 1 0.10],'String','左图只看见闭合曲线，右图的四支分别伸向窗口边界。', ...
    'HorizontalAlignment','center','FontSize',22,'EdgeColor','none')
fprintf('limits = [%g, %g]   grid = %d by %d\n',-L,L,size(X))

%% 【09】 T2　横纵坐标都取 −6 到 6
fig = figure;
L = 6;
[X,Y] = meshgrid(-L:0.01:L);
C = [-1/16 -1/4 -1];
labels = {'c = −1/16','c = −1/4','c = −1'};
for j = 1:3
    ax = axes(fig);
    c = C(j);
    if c == -1/4
        hold(ax,'on')
        for t = [-2 2]
            plot(ax,[-L L],[t t],'LineWidth',3,'Color','#125D96')
            plot(ax,[t t],[-L L],'LineWidth',3,'Color','#125D96')
        end
    else
        F = X.^2+Y.^2+c*X.^2.*Y.^2-4;
        contour(ax,X,Y,F,[0 0],'LineWidth',3,'LineColor','#125D96')
    end
    style301(ax,labels{j},'x','y',[-L L],[-L L],-4:2:4,-4:2:4)
    ax.Position = [0.042+(j-1)/3 0.25 0.24 0.43];
    ax.Title.Position = [0.5 1.16 0];
    ax.XLabel.Position = [1.20*L 0 0];
    ax.YLabel.Position = [0.49*L L 0];
end
annotation(fig,'textbox',[0 0.84 1 0.09],'String','固定步长 0.01，横纵坐标从 −6 到 6', ...
    'HorizontalAlignment','center','FontSize',26,'FontWeight','bold','EdgeColor','none')
annotation(fig,'textbox',[0 0.03 1 0.10],'String','左图的四角还各有一支，中图仍是两横两竖。', ...
    'HorizontalAlignment','center','FontSize',22,'EdgeColor','none')
fprintf('limits = [%g, %g]   grid = %d by %d\n',-L,L,size(X))
