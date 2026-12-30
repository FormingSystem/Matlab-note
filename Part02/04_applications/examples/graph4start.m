%% 【01】 G01 整秒记录之间还发生了什么
x = 0:0.01:3;
y = 73-4*(x-1.5).^2;
t = 0:3;
q = 73-4*(t-1.5).^2;
ax = axes(figure);
lines = plot(ax,x,y-64,'-',t,q-64,'s', ...
    [1.5 1.5],[0 9],'--',1.5,9,'o', ...
    'LineWidth',3.5,'MarkerSize',11);
colororder(ax,{'#16548C','#BD4016','#00725D','#783886','#734310','#12688A'})
lines(2).MarkerFaceColor = '#BD4016';
style4start(ax,'整秒记录之间还发生了什么','t / s','(q - 64) / KiB', ...
    [-0.3 3.35],[-1.5 10.5],0:0.5:3,0:9)
ax.Position([2 4]) = [0.16 0.69];
key = legend(ax,lines,{'公式曲线','整秒记录','峰值时刻','模型顶点'}, ...
    'Units','normalized','Orientation','horizontal','FontSize',18);
key.Position(1:2) = [0.5-key.Position(3)/2 0.025];
fprintf('sample %g KiB   model %g KiB\n',max(q),y(151))

%% 【02】 G02 从封口上方看一块菱形
s = 2;
u = 0:60:300;
x = s*cosd(u);
y = s*sind(u);
fig = figure('Color','w','Units','inches','Position',[1 1 16 9]);
ax = axes(fig,'Position',[0.04 0.05 0.92 0.9]);
fill(ax,[0 x([2 1 6])],[0 y([2 1 6])],[0.89 0.95 1])
hold(ax,'on')
p = [1:6 1];
r = [2 4 6];
for k = r
    plot(ax,[0 x(k)],[0 y(k)],'-','Color','#243E58','LineWidth',3)
end
plot(ax,[0 s],[0 0],'--','Color','#B24216','LineWidth',4)
plot(ax,x([2 6]),y([2 6]),':','Color','#00725D','LineWidth',4)
plot(ax,x(p),y(p),'-','Color','#243E58','LineWidth',3)
axis(ax,'equal')
axis(ax,[-2.7 6 -2.5 2.5])
axis(ax,'off')
opts = {'FontSize',23,'FontWeight','bold','FontName','Microsoft YaHei'};
text(ax,1.14*x,1.14*y,{'A','B','C','D','E','F'},opts{:}, ...
    'HorizontalAlignment','center')
text(ax,-0.32,0.22,'O',opts{:})
text(ax,2.8,1.48,'封口俯视图',opts{:})
text(ax,2.8,0.86,'O    三块菱形的公共顶点',opts{:})
text(ax,2.8,0.29,'B、D、F    侧壁高端',opts{:})
text(ax,2.8,-0.28,'A、C、E    侧壁低端',opts{:})
text(ax,2.8,-0.94,'OA    倾斜对角线的投影',opts{:},'Color','#B24216')
text(ax,2.8,-1.51,'BF    水平对角线',opts{:},'Color','#00725D')
fprintf('OA (plan) %g mm   BF %.6f mm\n',x(1),y(2)-y(6))

%% 【03】 G03 封口菱形的对角线与竖直方向
a = 60;
s = 2;
drop = s/tand(a);
u = linspace(0,a,61);
ax = axes(figure);
lines = plot(ax,[0 0],[0 -1.6],'-',[0 s],[0 -drop],'-', ...
    [0 s],[-drop -drop],'--', ...
    0.62*sind(u),-0.62*cosd(u),'-', ...
    'LineWidth',3.5,'MarkerSize',11);
colororder(ax,{'#16548C','#BD4016','#00725D','#783886','#734310','#12688A'})
style4start(ax,'封口菱形的对角线与竖直方向','x / mm','y / mm', ...
    [-0.85 3.15],[-1.9 0.38],-0.5:0.5:3,-1.5:0.5:0)
w = 0.69*9/16*(4/2.28);
ax.Position = [0.5-w/2 0.16 w 0.69];
key = legend(ax,lines,{'竖直向下','菱形对角线','水平跨度','夹角弧线'}, ...
    'Units','normalized','Orientation','horizontal','FontSize',18);
key.Position(1:2) = [0.5-key.Position(3)/2 0.025];
fprintf('angle %g deg    drop %.6f mm\n',a,drop)

%% 【04】 G04 同一面积模型，四个原档和一个新增档
a = [60 40 50 70];
S = 120+6*(sqrt(3)-cosd(a))./sind(a);
b = 40:0.1:70;
U = 120+6*(sqrt(3)-cosd(b))./sind(b);
V = 120+6*(sqrt(3)-cosd(55))/sind(55);
ax = axes(figure);
lines = plot(ax,b-55,U-128,'-',a-55,S-128,'s', ...
    0,V-128,'o',[-5 5],S([3 1])-128,'--', ...
    'LineWidth',3.5,'MarkerSize',11);
colororder(ax,{'#16548C','#BD4016','#00725D','#783886','#734310','#12688A'})
style4start(ax,'同一面积模型，四个原档和一个新增档','角差 / °','面积差 / mm²', ...
    [-18 18],[-0.16 1.2],-15:5:15,0:0.2:1)
ax.Position([2 4]) = [0.16 0.69];
key = legend(ax,lines,{'模型的等步长取样','原有四档','新增 55 度','两档比较'}, ...
    'Units','normalized','Orientation','horizontal','FontSize',18);
key.Position(1:2) = [0.5-key.Position(3)/2 0.025];
fprintf('50 vs 60: %.6f  at 55: %.6f\n',S(1)-S(3),V)
