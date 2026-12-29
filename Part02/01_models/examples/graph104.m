%% 【01】 三种底数与同一个点
fig = figure;
ax = axes(fig);
x = -3:0.01:3;
plot(ax,x,0.5.^x,'-',x,1.^x,'--',x,2.^x,'-.',LineWidth=3.5)
colororder(ax,{'#1463A0','#B94A0C','#007965'})
style901(ax,'底数改变，三条曲线仍经过 (0, 1)','x','y', ...
    [-3.3 3.3],[-0.9 9.6],-3:3,[0 2 4 6 8])
legend(ax,{'(1/2)^x','1^x','2^x'},Location='northeast', ...
    Orientation='horizontal',FontSize=22)
q = -1:1;
fprintf('%2d  %.1f  %.1f  %.1f\n',[q;0.5.^q;1.^q;2.^q])

%% 【02】 翻转平移与水平渐近线
fig = figure;
ax = axes(fig);
x = -3:0.01:3;
p = plot(ax,x,4-2.^x,'-',[-3 3],[4 4],'--',LineWidth=3.5);
colororder(ax,{'#1463A0','#B94A0C'})
hold(ax,'on')
q = [0 2];
plot(ax,q,4-2.^q,'o',MarkerFaceColor='#1463A0',MarkerSize=12,Color='#1463A0')
hold(ax,'off')
style901(ax,'横坐标越靠左，曲线从下方越接近直线 y = 4','x','y', ...
    [-3.4 3.5],[-4.6 5.3],-3:3,[-4 -2 0 2])
legend(ax,p,{'4 − 2^x','y = 4'},Location='southwest',FontSize=22)
q = [-3 -2 0 2 3];
fprintf('%2d  %8.5f  %8.5f\n',[q;4-2.^q;2.^q])

%% 【03】 两个窗口里的指数与平方
fig = figure;
right = [5 8];
top = [35 280];
step = [4 32];
for j = 1:2
    ax = axes(fig);
    x = -2:0.01:right(j);
    plot(ax,x,2.^x,'-',x,x.^2,'--',LineWidth=3.5)
    colororder(ax,{'#1463A0','#B94A0C'})
    style901(ax,"画到 x = "+right(j),'x','y', ...
        [-2.4 right(j)+0.6],[-0.1 1]*top(j),-2:2:right(j),0:step(j):top(j))
    ax.Position = [0.04+0.5*(j-1) 0.06 0.40 0.79];
    legend(ax,{'2^x','x^2'},Location='north',FontSize=21)
    if j == 1
        rootsX = [fzero(@(u) 2.^u-u.^2,[-1 0]) 2 4];
        hold(ax,'on')
        plot(ax,rootsX,rootsX.^2,'ko',MarkerSize=7,MarkerFaceColor='k', ...
            HandleVisibility='off')
        hold(ax,'off')
    end
end
q = [-1 0 2 3 4 5 8];
fprintf('%2d  %5.1f  %2d\n',[q;2.^q;q.^2])

%% 【04】 整批翻倍与连续增长
fig = figure;
ax = axes(fig);
t = 0:0.005:2;
a = plot(ax,t,5*2.^(t/0.5),Color='#1463A0',LineWidth=3.5);
hold(ax,'on')
q = 0:0.5:2;
y = 5*2.^(q/0.5);
b = plot(ax,[q(1:4);q(2:5)],[y(1:4);y(1:4)],Color='#B94A0C',LineWidth=4);
plot(ax,q(2:5),y(1:4),'o',Color='#B94A0C',MarkerFaceColor='w', ...
    MarkerSize=12,LineWidth=2.5)
plot(ax,q,y,'o',Color='#B94A0C',MarkerFaceColor='#B94A0C',MarkerSize=12)
hold(ax,'off')
style901(ax,'每 0.5 秒翻倍一次，间隔内的取值有两种约定','t (s)','容量 (KiB)', ...
    [-0.12 2.18],[-8 95],0:0.25:2,[0 5 10 20 40 60 80])
legend(ax,[a b(1)],{'连续增长','整批翻倍'},Location='north', ...
    Orientation='horizontal',FontSize=21)
s = [0 0.25 0.5 0.75 2];
fprintf('%.2f  %2d  %6.3f\n',[s;5*2.^floor(s/0.5);5*2.^(s/0.5)])

%% 【05】 四个拟合点与一个外推检验点
fig = figure;
ax = axes(fig);
t = 0:3;
y = [5 9 21 39];
b = (100:250)'/100;
W = b.^t;
A = sum(W.*y,2)./sum(W.^2,2);
S = sum((A.*W-y).^2,2);
[~,k] = min(S);
f = @(s) A(k)*b(k).^s;
u = 0:0.01:3;
v = 3:0.01:4;
p = plot(ax,u,f(u),'-',v,f(v),'--',LineWidth=3.5);
colororder(ax,{'#1463A0','#007965'})
hold(ax,'on')
a = plot(ax,t,y,'o',Color='#B94A0C',MarkerFaceColor='#B94A0C',MarkerSize=12);
test = 76;
c = plot(ax,4,test,'d',Color='#832B83',MarkerSize=9,LineWidth=2);
plot(ax,4,f(4),'o',Color='#007965',MarkerSize=6,MarkerFaceColor='#007965')
hold(ax,'off')
style901(ax,'只用前四笔拟合，再用第 4 秒的读数检验','t (s)','容量 (KiB)', ...
    [-0.24 4.28],[-8 96],0:4,[0 10 20 40 60 80])
legend(ax,[p(1) p(2) a c],{'拟合区间','外推','拟合点','检验点'}, ...
    Location='north',Orientation='horizontal',FontSize=21)
text(ax,3.23,84,sprintf('外推 %.3f',f(4)),FontSize=20,Color='#007965')
text(ax,4,64,sprintf('检验 %d',test),HorizontalAlignment='center', ...
    FontSize=20,Color='#832B83')
fprintf('%.5f  %.2f  %.5f  %d\n',[A(k) b(k) f(4) test])

%% 【06】 非零起点的衰减记录
fig = figure;
ax = axes(fig);
t = [1 2 4 5];
y = [4 2 0.5 0.25];
f = @(s) 8*0.5.^s;
u = 1:0.01:5;
v = 0:0.01:1;
p = plot(ax,u,f(u),'-',v,f(v),'--',LineWidth=3.5);
colororder(ax,{'#1463A0','#007965'})
hold(ax,'on')
a = plot(ax,t,y,'o',Color='#B94A0C',MarkerFaceColor='#B94A0C',MarkerSize=12);
c = plot(ax,3,1,'d',Color='#832B83',MarkerSize=16,LineWidth=3);
d = plot(ax,0,f(0),'s',Color='#007965',MarkerSize=13,LineWidth=3);
hold(ax,'off')
style901(ax,'首笔电压在 1 ms，零时刻的电压由模型外推','t (ms)','电压 (V)', ...
    [-0.38 5.43],[-0.8 9.3],0:5,[0 1 2 4 6 8])
legend(ax,[p(1) p(2) d a c],{'模型','外推','零时预测','拟合点','检验点'}, ...
    Location='northeast',Orientation='horizontal',FontSize=21)
q = 0:5;
fprintf('%d  %.2f\n',[q;f(q)])

%% 【07】 自然指数函数与另外两条曲线
fig = figure;
ax = axes(fig);
x = -2:0.01:2;
plot(ax,x,2.^x,'--',x,exp(x),'-',x,3.^x,'-.',LineWidth=3.5)
colororder(ax,{'#B94A0C','#1463A0','#007965'})
style901(ax,'横坐标变号，三条曲线的高低次序反转','x','y', ...
    [-2.22 2.24],[-0.95 10],-2:2,0:2:8)
legend(ax,{'2^x','e^x','3^x'},Location='northwest',FontSize=22)
q = -1:1;
fprintf('%2d  %.4f  %.4f  %.4f\n',[q;2.^q;exp(q);3.^q])

%% 【08】 边界两侧的采样点
fig = figure(WindowStyle='normal',Color='w',Position=[40 40 1280 720], ...
    PaperUnits='inches',PaperPosition=[0 0 16 9]);
ax = axes(fig);
x = 6.7:0.001:7.1;
p = plot(ax,x,exp(x),'-',[6.7 7.1],[1000 1000],'--',LineWidth=3.5);
colororder(ax,{'#1463A0','#B94A0C'})
hold(ax,'on')
q = (67:71)/10;
s = plot(ax,q,exp(q),'o',Color='#007965',MarkerFaceColor='#007965',MarkerSize=11);
hold(ax,'off')
set(ax,FontName='Microsoft YaHei',FontSize=21,LineWidth=1.5, ...
    XLim=[6.68 7.12],YLim=[780 1260],XTick=q,YTick=800:100:1200)
xticklabels(ax,compose('%.1f',q))
grid(ax,'on')
xlabel(ax,'x')
ylabel(ax,'y',Rotation=0)
title(ax,'横坐标每隔 0.1 取一点，哪一笔先超过 1000？',FontSize=27)
legend(ax,[p(1) p(2) s],{'e^x','阈值 1000','采样点'},Location='northwest',FontSize=21)
fprintf('%.1f  %9.4f\n',[q;exp(q)])
