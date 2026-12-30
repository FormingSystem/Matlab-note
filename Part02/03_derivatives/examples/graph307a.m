%% 【01】 V01　两个反向时刻
s = @(t) t.^3-9*t.^2+15*t;
v = @(t) 3*(t-1).*(t-5);
a = @(t) 6*(t-3);
t = 0:0.01:6;
Y = [s(t);v(t);a(t)];
bounds = [-29 10;-15 18;-21 21];
tick = {-25:5:5,-10:5:15,-18:6:18};
names = {'位置（m）','速度（m/s）','加速度（m/s²）'};
yname = 'sva';
fig = figure;
for j = 1:3
    ax = axes(fig);
    plot(ax,t,Y(j,:),'LineWidth',3,'Color','#125D96')
    style301(ax,names{j},'t',yname(j),[-0.4 6.3],bounds(j,:),0:6,tick{j})
    ax.Position = [0.073+(j-1)*0.327 0.405 0.229 0.452];
    ax.YLabel.Position(1) = 0.25;
end
k = [0 1 5 6];
x = s(k);
u = 0.44+0.48*(x-min(x))/(max(x)-min(x));
for j = 1:numel(k)-1
    y = 0.267-0.095*(j-1);
    txt = sprintf('%g～%g s    %.4g → %.4g m',k(j),k(j+1),x(j),x(j+1));
    annotation(fig,'textbox',[0.065 y-0.04 0.36 0.08],'String',txt, ...
        'VerticalAlignment','middle','EdgeColor','none','FontSize',19)
    annotation(fig,'arrow',u(j:j+1),[y y],'LineWidth',3,'Color','#B74709')
end
fprintf('step (m) = % .5f\n',diff(x))

%% 【02】 V02　过峰后继续回程
s = @(t) 8*t./(t.^2+4);
v = @(t) 8*(4-t.^2)./(t.^2+4).^2;
a = @(t) 16*t.*(t.^2-12)./(t.^2+4).^3;
t = 0:0.01:6;
Y = [s(t);v(t);a(t)];
bounds = [-0.25 2.3;-0.5 2.3;-1.8 0.45];
tick = {0:0.5:2,0:0.5:2,-1.5:0.5:0};
names = {'位置（m）','速度（m/s）','加速度（m/s²）'};
yname = 'sva';
fig = figure;
for j = 1:3
    ax = axes(fig);
    plot(ax,t,Y(j,:),'LineWidth',3,'Color','#125D96')
    style301(ax,names{j},'t',yname(j),[-0.4 6.3],bounds(j,:),0:6,tick{j})
    ax.Position = [0.073+(j-1)*0.327 0.405 0.229 0.452];
    ax.YLabel.Position(1) = 0.25;
end
k = [0 2 6];
x = s(k);
u = 0.44+0.48*(x-min(x))/(max(x)-min(x));
for j = 1:numel(k)-1
    y = 0.267-0.095*(j-1);
    txt = sprintf('%g～%g s    %.4g → %.4g m',k(j),k(j+1),x(j),x(j+1));
    annotation(fig,'textbox',[0.065 y-0.04 0.36 0.08],'String',txt, ...
        'VerticalAlignment','middle','EdgeColor','none','FontSize',19)
    annotation(fig,'arrow',u(j:j+1),[y y],'LineWidth',3,'Color','#B74709')
end
fprintf('step (m) = % .5f\n',diff(x))

%% 【03】 V03　一个周期内的路程
s = @(t) 2*sinpi(t/3);
v = @(t) 2*pi/3*cospi(t/3);
a = @(t) -2*(pi/3)^2*sinpi(t/3);
t = 0:0.01:6;
Y = [s(t);v(t);a(t)];
bounds = [-2.6 2.6;-2.6 2.6;-2.6 2.6];
tick = {-2:2,-2:2,-2:2};
names = {'位置（m）','速度（m/s）','加速度（m/s²）'};
yname = 'sva';
fig = figure;
for j = 1:3
    ax = axes(fig);
    plot(ax,t,Y(j,:),'LineWidth',3,'Color','#125D96')
    style301(ax,names{j},'t',yname(j),[-0.4 6.3],bounds(j,:),0:6,tick{j})
    ax.Position = [0.073+(j-1)*0.327 0.405 0.229 0.452];
    ax.YLabel.Position(1) = 0.25;
end
k = [0 1.5 4.5 6];
x = s(k);
u = 0.44+0.48*(x-min(x))/(max(x)-min(x));
for j = 1:numel(k)-1
    y = 0.267-0.095*(j-1);
    txt = sprintf('%g～%g s    %.4g → %.4g m',k(j),k(j+1),x(j),x(j+1));
    annotation(fig,'textbox',[0.065 y-0.04 0.36 0.08],'String',txt, ...
        'VerticalAlignment','middle','EdgeColor','none','FontSize',19)
    annotation(fig,'arrow',u(j:j+1),[y y],'LineWidth',3,'Color','#B74709')
end
fprintf('step (m) = % .5f\n',diff(x))

%% 【04】 V04　由静止出发再折返
s = @(t) t.^2.*exp(-t);
v = @(t) t.*(2-t).*exp(-t);
a = @(t) (t.^2-4*t+2).*exp(-t);
t = 0:0.01:6;
Y = [s(t);v(t);a(t)];
bounds = [-0.1 0.62;-0.23 0.53;-0.57 2.25];
tick = {0:0.1:0.5,-0.2:0.1:0.4,-0.5:0.5:2};
names = {'位置（m）','速度（m/s）','加速度（m/s²）'};
yname = 'sva';
fig = figure;
for j = 1:3
    ax = axes(fig);
    plot(ax,t,Y(j,:),'LineWidth',3,'Color','#125D96')
    style301(ax,names{j},'t',yname(j),[-0.4 6.3],bounds(j,:),0:6,tick{j})
    ax.Position = [0.073+(j-1)*0.327 0.405 0.229 0.452];
    ax.YLabel.Position(1) = 0.25;
end
k = [0 2 6];
x = s(k);
u = 0.44+0.48*(x-min(x))/(max(x)-min(x));
for j = 1:numel(k)-1
    y = 0.267-0.095*(j-1);
    txt = sprintf('%g～%g s    %.4g → %.4g m',k(j),k(j+1),x(j),x(j+1));
    annotation(fig,'textbox',[0.065 y-0.04 0.36 0.08],'String',txt, ...
        'VerticalAlignment','middle','EdgeColor','none','FontSize',19)
    annotation(fig,'arrow',u(j:j+1),[y y],'LineWidth',3,'Color','#B74709')
end
fprintf('step (m) = % .5f\n',diff(x))

%% 【05】 V05　两幅速度图
fig = figure;
t = 0:0.005:4;
Y = [4-(t-1).^2;t.*(t-2)];
label = {'甲','乙'};
for j = 1:2
    ax = axes(fig);
    plot(ax,t,Y(j,:),'LineWidth',3,'Color','#125D96')
    style301(ax,label{j},'t (s)','v (m/s)',[-0.25 4.25],[-6 9],0:4,-4:2:8)
    ax.Position = [0.068+(j-1)*0.5 0.12 0.345 0.73];
    ax.YLabel.Position(1) = 0.13;
end
fprintf('t = 2   A = %.2f   B = %.2f\n',Y(:,t==2))

%% 【06】 V06　两幅位置图
fig = figure;
t = 0:0.005:4;
Y = [t.*(t-3).^2;(t-2).^3-1];
label = {'甲','乙'};
for j = 1:2
    ax = axes(fig);
    plot(ax,t,Y(j,:),'LineWidth',3,'Color','#125D96')
    style301(ax,label{j},'t (s)','s (m)',[-0.25 4.25],[-10 8],0:4,-8:2:6)
    ax.Position = [0.068+(j-1)*0.5 0.12 0.345 0.73];
    ax.YLabel.Position(1) = 0.13;
end
fprintf('t = 2   A = %.2f   B = %.2f\n',Y(:,t==2))

%% 【07】 V07　折线表示的速度
t = [0 2 3 4 6 8];
v = [-2 2 2 0 0 -2];
ax = axes(figure);
plot(ax,t,v,'-o','LineWidth',4,'MarkerSize',9,'Color','#125D96', ...
    'MarkerFaceColor','#125D96')
style301(ax,'速度随时间的变化','t (s)','v (m/s)', ...
    [-0.5 8.5],[-2.6 2.6],0:8,-2:2)
fprintf('vertices = %d\n',numel(t))

%% 【08】 V08　开区间上的加速度
t = [0 2 3 4 6 8];
v = [-2 2 2 0 0 -2];
a = diff(v)./diff(t);
ax = axes(figure);
hold(ax,'on')
for j = 1:numel(a)
    plot(ax,t(j:j+1),[a(j) a(j)],'-o','LineWidth',4, ...
        'Color','#B74709','MarkerSize',11,'MarkerFaceColor','w')
end
style301(ax,'各段内的加速度','t (s)','a (m/s²)', ...
    [-0.5 8.5],[-2.6 2.6],0:8,-2:2)
fprintf('open segments = %d\n',numel(a))
