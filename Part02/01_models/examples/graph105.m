%% 【01】 水平线与立方、平方曲线的交点
fig = figure;
x = -1.5:0.01:1.5;
powerList = [3 2];
titles = ["立方曲线与水平线","平方曲线与水平线"];
for j = 1:2
    ax = axes(fig);
    n = powerList(j);
    y = x.^n;
    p = plot(ax,x,y,'-',[-1.5 1.5],[1 1],'--',LineWidth=3.5);
    colororder(ax,{'#1463A0','#B94A0C'})
    hold(ax,'on')
    plot(ax,x(y==1),y(y==1),'ko',MarkerFaceColor='k',MarkerSize=11)
    hold(ax,'off')
    style901(ax,titles(j),'x','y',[-1.7 1.7],[-3.9 3.9],-1:1,[-3:0 2 3])
    text(ax,-0.07,1,'1',HorizontalAlignment='right',BackgroundColor='w',FontSize=20)
    ax.Position = [0.04+0.5*(j-1) 0.06 0.40 0.79];
    legend(ax,p,["x^"+n,"y = 1"],Location='northwest',FontSize=21)
end
q = -1:1;
fprintf('%2d  %2d  %2d\n',[q;q.^3;q.^2])

%% 【02】 平方根函数与反函数的图像
fig = figure;
ax = axes(fig);
x = -2:0.001:2;
y = sqrt(x+2);
p = plot(ax,x,y,'-',y,x,'-',[-2.4 2.4],[-2.4 2.4],'--',LineWidth=3);
colororder(ax,{'#1463A0','#B94A0C','#67717A'})
hold(ax,'on')
plot(ax,-1,1,'o',Color='#1463A0',MarkerFaceColor='#1463A0',MarkerSize=12)
plot(ax,1,-1,'o',Color='#B94A0C',MarkerFaceColor='#B94A0C',MarkerSize=12)
hold(ax,'off')
style901(ax,'横纵坐标互换，点 (−1, 1) 变成 (1, −1)','x','y', ...
    [-2.5 2.5],[-2.5 2.5],-2:2,-2:2)
set(findobj(ax,'Tag','origin'),Position=[-0.1 0.35 0])
legend(ax,p,{'原函数','反函数','y = x'},Location='northwest',FontSize=21)
q = [-2 -1 0 2];
v = sqrt(q+2);
fprintf('%2d  %6.4f  %6.4f  %2d\n',[q;v;v;q])

%% 【03】 两种底数的指数函数与对数函数
fig = figure;
bases = [2 0.5];
x = -2:0.01:2;
for j = 1:2
    ax = axes(fig);
    b = bases(j);
    y = b.^x;
    plot(ax,x,y,'-',y,x,'-',[-2.2 4.2],[-2.2 4.2],'--',LineWidth=3)
    colororder(ax,{'#1463A0','#B94A0C','#67717A'})
    style901(ax,"底数 b = "+b,'x','y',[-2.4 4.6],[-2.4 4.6],-2:2:4,-2:2:4)
    set(findobj(ax,'Tag','origin'),Position=[-0.15 0.50 0])
    ax.Position = [0.045+0.5*(j-1) 0.15 0.40 0.71];
    legend(ax,{'b^x','log_b x','y = x'},Orientation='horizontal', ...
        Position=[0.12+0.5*(j-1) 0.035 0.25 0.075],FontSize=21)
    q = -2:2;
    v = b.^q;
    fprintf('%.1f  %2d  %4.2f  %4.2f  %2d\n',[b*ones(size(q));q;v;v;q])
end

%% 【04】 不同底数的三条对数曲线
fig = figure;
ax = axes(fig);
x = 1/16:1/128:8;
p = plot(ax,x,log2(x),'-',x,log10(x),'--',x,log2(1./x),'-.',LineWidth=3.5);
colororder(ax,{'#1463A0','#B94A0C','#007965'})
hold(ax,'on')
plot(ax,1,0,'ko',MarkerFaceColor='k',MarkerSize=11)
hold(ax,'off')
style901(ax,'三条对数曲线都经过 (1, 0)','x','y', ...
    [-0.65 8.5],[-4.5 4.5],0:8,-4:4)
legend(ax,p,{'log_2 x','log_{10} x','log_{0.5} x'},Location='north', ...
    Orientation='horizontal',FontSize=21)
q = [0.25 0.5 1 2 4 8];
fprintf('%4.2f  %2d  %7.4f  %2d\n',[q;log2(q);log10(q);log2(1./q)])

%% 【05】 自然对数曲线与竖直渐近线
fig = figure;
ax = axes(fig);
x = 0.05:0.01:6;
y = log(x);
p = plot(ax,x,y,'-',x+1,y+1,'-',[1 1],[-3.3 3.4],'--',LineWidth=3);
colororder(ax,{'#1463A0','#B94A0C','#67717A'})
hold(ax,'on')
plot(ax,1,0,'o',Color='#1463A0',MarkerFaceColor='#1463A0',MarkerSize=12)
plot(ax,2,1,'o',Color='#B94A0C',MarkerFaceColor='#B94A0C',MarkerSize=12)
hold(ax,'off')
style901(ax,'向右移 1，再向上移 1，点 (1, 0) 移到 (2, 1)','x','y', ...
    [-0.6 7.5],[-3.5 3.6],[0 2:7],-3:3)
text(ax,1,-0.36,'1',HorizontalAlignment='center',BackgroundColor='w',FontSize=20)
legend(ax,p,{'ln x','ln(x − 1) + 1','x = 1'},Location='southeast',FontSize=21)
q = [0.25 1 2 4 6];
fprintf('%4.2f  %7.4f  %4.2f  %7.4f\n',[q;log(q);q+1;log(q)+1])

%% 【06】 自然对数与平方根的增长
fig = figure;
right = [4 100];
step = [1 20];
top = [2.5 12];
gap = [0.5 2];
for j = 1:2
    ax = axes(fig);
    x = 1:0.01:right(j);
    plot(ax,x,log(x),'-',x,sqrt(x),'-',LineWidth=3.5)
    colororder(ax,{'#1463A0','#B94A0C'})
    style901(ax,"从 x = 1 画到 "+right(j),'x','y', ...
        [-0.12 1.12]*right(j),[-0.12 1]*top(j),0:step(j):right(j),0:gap(j):top(j)-gap(j))
    ax.Position = [0.04+0.5*(j-1) 0.06 0.40 0.79];
    legend(ax,{'ln x','sqrt(x)'},Location='north',Orientation='horizontal',FontSize=21)
end
q = [1 4 10 100];
fprintf('%3d  %7.4f  %7.4f\n',[q;log(q);sqrt(q)])

%% 【07】 正弦的单调分支与反正弦
fig = figure;
ax = axes(fig);
x = linspace(-pi/2,pi/2,601);
y = sin(x);
p = plot(ax,x,y,'-',y,x,'-',[-1.8 1.8],[-1.8 1.8],'--',LineWidth=3);
colororder(ax,{'#1463A0','#B94A0C','#67717A'})
hold(ax,'on')
plot(ax,[-pi/2 pi/2],[-1 1],'o',Color='#1463A0',MarkerFaceColor='#1463A0',MarkerSize=11)
plot(ax,[-1 1],[-pi/2 pi/2],'o',Color='#B94A0C',MarkerFaceColor='#B94A0C',MarkerSize=11)
hold(ax,'off')
ticks = [-pi/2 -1 0 1 pi/2];
style901(ax,'交换正弦分支的横纵坐标，得到反正弦图像','x','y', ...
    [-2 2],[-2 2],ticks,ticks)
set(findobj(ax,'Tag','origin'),Position=[-0.08 0.28 0])
labels = {'−π/2','−1','','1','π/2'};
xticklabels(ax,labels)
yticklabels(ax,labels)
legend(ax,p,{'sin(x)','asin(x)','y = x'},Location='northwest',FontSize=21)
q = [-pi/2 -pi/6 0 pi/6 pi/2];
fprintf('%8.5f  %5.2f  %8.5f\n',[q;sin(q);asin(sin(q))])

%% 【08】 反正切的两条水平渐近线
fig = figure;
ax = axes(fig);
x = -8:0.01:8;
plot(ax,x,atan(x),'-',[-8 8],[pi/2 pi/2],'--',[-8 8],[-pi/2 -pi/2],'--',LineWidth=3)
colororder(ax,{'#1463A0','#B94A0C','#B94A0C'})
style901(ax,'反正切的值在 −π/2 与 π/2 之间，不含两端','x','y', ...
    [-8.6 8.6],[-1.95 1.95],-8:2:8,0)
set(findobj(ax,'Tag','origin'),Position=[-0.2 0.28 0])
text(ax,[-0.2 -0.2],[-pi/2 pi/2],{'−π/2','π/2'},HorizontalAlignment='right', ...
    BackgroundColor='w',Margin=6,FontSize=20)
legend(ax,{'atan(x)','y = π/2','y = −π/2'},Position=[0.12 0.55 0.16 0.18],FontSize=21)
q = [-8 -1 0 1 8];
fprintf('%2d  %8.5f  %7.5f\n',[q;atan(q);pi/2-abs(atan(q))])
