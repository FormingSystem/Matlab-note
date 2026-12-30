%% 【01】 向右为正的衰减振动
fig = figure;
t = linspace(0,2,1201);
w = 3*pi;
s = 3*exp(-t).*sin(w*t);
v = 3*exp(-t).*(w*cos(w*t)-sin(w*t));
for k = 1:2
    ax = axes(fig);
    if k == 1
        plot(ax,t,s,'LineWidth',3)
        style301(ax,'位移  s  (mm，向右为正)','t / s','s',[-0.14 2.12],[-3 3],0:0.5:2,-2:2)
    else
        plot(ax,t,v,'Color','#B74512','LineWidth',3)
        style301(ax,'速度  v  (mm/s)','t / s','v',[-0.14 2.12],[-25 33],0:0.5:2,-20:10:30)
    end
    ax.Position = [0.066+(k-1)*0.5 0.12 0.36 0.73];
end
fprintf('t = 0 s   s = %g mm   v = %.5f mm/s\n',s(1),v(1))

%% 【02】 连续比例首次达到九成
fig = figure;
ax = axes(fig);
t = 0:0.005:8;
p = 1./(1+7*exp(-0.8*t));
a = interp1(p,t,0.9);
plot(ax,t,p,'LineWidth',3)
hold(ax,'on')
plot(ax,[0 a a],[0.9 0.9 0],'--','LineWidth',2.5,'Color','#BD440F')
plot(ax,a,0.9,'ko','MarkerFaceColor','k','MarkerSize',9)
text(ax,a+0.16,0.78,'p = 0.9','Color','#A13C10','FontSize',21)
style301(ax,'校准完成比例与九成门限（时间用分钟）','t','p', ...
    [-0.4 8.4],[-0.09 1.08],0:8,0:0.1:1)
fprintf('plot step = %.3f min\n',t(2)-t(1))

%% 【03】 拟合八次计数再验证下一次
fig = figure;
ax = axes(fig);
t = 0:7;
y = [120 134 153 173 191 219 242 274];
p = polyfit(t,log(y),1);
F = @(x) exp(polyval(p,x));
x = 0:0.01:8;
prediction = F(8);
observed = 297;
plot(ax,x,F(x),'LineWidth',3)
hold(ax,'on')
plot(ax,t,y,'o','Color','#154B83','MarkerFaceColor','#D6EBFF','MarkerSize',10,'LineWidth',2)
plot(ax,8,prediction,'d','Color','#146542','MarkerFaceColor','#146542','MarkerSize',10)
plot(ax,8,observed,'s','Color','#C34612','MarkerFaceColor','#C34612','MarkerSize',10)
style301(ax,'队列中的记录条数（时间用分钟）','t','N', ...
    [-0.4 8.6],[-25 345],0:8,0:50:300)
legend(ax,{'指数模型','拟合组','预测','留出记录'},'Location','east','FontSize',18)
fprintf('forecast = %.5f   observed = %g   error = %.5f\n', ...
    prediction,observed,prediction-observed)

%% 【04】 在正弦外面取绝对值
fig = figure;
b = [-2.8 -pi/2 0 pi/2 2.8];
ax = axes(fig);
for j = 1:4
    x = linspace(b(j),b(j+1),401);
    plot(ax,x,abs(sin(2*x)),'Color','#125D96','LineWidth',3)
    hold(ax,'on')
end
style301(ax,'F(x) = |sin(2x)|','x','F',[-3 3],[-0.3 1.3],-2:2,0:0.25:1)
ax.Position = [0.071 0.12 0.36 0.73];
ax = axes(fig);
for j = 1:4
    x = linspace(b(j),b(j+1),401);
    mid = x(201);
    d = 2*cos(2*x)*sign(sin(2*mid));
    plot(ax,x,d,'Color','#BD440F','LineWidth',3)
    hold(ax,'on')
end
z = b(2:4);
plot(ax,[z z],[-2 -2 -2 2 2 2],'ko','MarkerFaceColor','w','MarkerSize',10,'LineWidth',2)
style301(ax,'F 的导数（空圈处无定义）','x','F′',[-3 3],[-2.6 2.6],-2:2,-2:2)
ax.Position = [0.566 0.12 0.36 0.73];
fprintf('excluded from derivative: %.6f %.6f %.6f\n',z)

%% 【05】 在正弦里面取绝对值
fig = figure;
x = linspace(0,2.8,801);
ax = axes(fig);
plot(ax,[-fliplr(x(2:end)) x],[fliplr(sin(2*x(2:end))) sin(2*x)],'LineWidth',3)
style301(ax,'G(x) = sin(2|x|)','x','G',[-3 3],[-1.3 1.3],-2:2,-1:0.5:1)
ax.Position = [0.071 0.12 0.36 0.73];
ax = axes(fig);
d = 2*cos(2*x);
plot(ax,-x,-d,'Color','#BD440F','LineWidth',3)
hold(ax,'on')
plot(ax,x,d,'Color','#BD440F','LineWidth',3)
plot(ax,[0 0],[-2 2],'ko','MarkerFaceColor','w','MarkerSize',10,'LineWidth',2)
style301(ax,'G 的导数（空圈处无定义）','x','G′',[-3 3],[-2.6 2.6],-2:2,-2:2)
ax.Position = [0.566 0.12 0.36 0.73];
fprintf('at x = 0: left slope = %g   right slope = %g\n',-d(1),d(1))

%% 【06】 同一底数下切点与横轴截距
fig = figure;
ax = axes(fig);
x = -1.1:0.005:2.7;
a = [1 2];
y = 2.^(a-1);
m = log(2)*y;
c = a-y./m;
plot(ax,x,2.^(x-1),'LineWidth',3)
hold(ax,'on')
for j = 1:2
    u = [c(j)-0.25 2.65];
    plot(ax,u,y(j)+m(j)*(u-a(j)),'--','LineWidth',3)
end
plot(ax,a,y,'ko','MarkerSize',9,'MarkerFaceColor','k')
plot(ax,c,[0 0],'ks','MarkerSize',10,'MarkerFaceColor','#F4B449','LineWidth',2)
plot(ax,[a;a],[0 0;y],':','LineWidth',2,'Color','#415268')
style301(ax,'两个切点和两条切线的横轴截距','x','y', ...
    [-1.25 2.85],[-0.55 3.6],-1:0.5:2.5,0:0.5:3)
legend(ax,{'指数曲线','切线一','切线二','切点','横轴截距'},'Location','northwest','FontSize',18)
fprintf('a = %g   c = %.6f   a-c = %.6f\n',[a;c;a-c])
