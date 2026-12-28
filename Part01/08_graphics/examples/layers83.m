%% 【01】 一次调用画两路电压
t = [0 1 4]; y = [3 1 5];
u = [0 3]; v = [2 4];
f = figure; ax = axes(f);
h = plot(ax,t,y,'b-o',u,v,'r--s');
disp([numel(h) ishold(ax)])
disp([h(1).YData(end) h(2).YData(end)])

%% 【02】 分两次画在同一套轴上
t = [0 1 4]; y = [3 1 5];
u = [0 3]; v = [2 4];
f = figure; ax = axes(f);
a = plot(ax,t,y,'b-o');
disp([isgraphics(a) ishold(ax)])
b = plot(ax,u,v,'r--s');
disp([isgraphics(a) isgraphics(b) ishold(ax)])

%% 【03】 保留甲路再画乙路
t = [0 1 4]; y = [3 1 5];
u = [0 3]; v = [2 4];
f = figure; ax = axes(f);
a = plot(ax,t,y,'b-o');
hold(ax,'on')
b = plot(ax,u,v,'r--s');
disp([isgraphics(a) isgraphics(b) ishold(ax)])
hold(ax,'off')
disp([isgraphics(a) isgraphics(b) ishold(ax)])

%% 【04】 关闭叠画后再调用 plot
t = [0 1 4]; y = [3 1 5];
u = [0 3]; v = [2 4];
f = figure; ax = axes(f);
a = plot(ax,t,y,'b-o'); hold(ax,'on')
b = plot(ax,u,v,'r--s'); hold(ax,'off')
disp([isgraphics(a) isgraphics(b)])
c = plot(ax,[0 4],[3 3],'k-');
disp([isgraphics(a) isgraphics(b) isgraphics(c)])

%% 【05】 先画乙路再画甲路
t = [0 1 4]; y = [3 1 5];
u = [0 3]; v = [2 4];
f = figure; ax = axes(f);
b = plot(ax,u,v,'r--s',DisplayName='乙');
hold(ax,'on')
a = plot(ax,t,y,'b-o',DisplayName='甲');
hold(ax,'off')
g = legend(ax,'show');
disp([g.String{1} ' ' g.String{2}])

%% 【06】 只按位置填写名称
t = [0 1 4]; y = [3 1 5];
u = [0 3]; v = [2 4];
f = figure; ax = axes(f);
b = plot(ax,u,v,'r--s'); hold(ax,'on')
a = plot(ax,t,y,'b-o'); hold(ax,'off')
g = legend(ax,'甲','乙');
disp([g.String{1} ' ' g.String{2}])
disp([a.DisplayName ' ' b.DisplayName])
disp([a.YData(end) b.YData(end)])

%% 【07】 指定图例的曲线顺序
t = [0 1 4]; y = [3 1 5];
u = [0 3]; v = [2 4];
f = figure; ax = axes(f);
b = plot(ax,u,v,'r--s'); hold(ax,'on')
a = plot(ax,t,y,'b-o'); hold(ax,'off')
g = legend(ax,[a b],'甲','乙',Location='northwest');
disp([g.String{1} ' ' g.String{2}])
disp([a.DisplayName ' ' b.DisplayName])
disp([a.YData(end) b.YData(end)])

%% 【08】 给有图例的轴加一条线
t = [0 1 4]; y = [3 1 5];
u = [0 3]; v = [2 4];
f = figure; ax = axes(f);
h = plot(ax,t,y,'b-o',u,v,'r--s');
g = legend(ax,h,'甲','乙');
hold(ax,'on')
c = plot(ax,[0 4],[3 3],'k-',DisplayName='基准');
hold(ax,'off')
disp([numel(g.String) isgraphics(c)])

%% 【09】 图例只列两路电压
t = [0 1 4]; y = [3 1 5];
u = [0 3]; v = [2 4];
f = figure; ax = axes(f);
h = plot(ax,t,y,'b-o',u,v,'r--s');
g = legend(ax,h,'甲','乙');
g.AutoUpdate = 'off'; hold(ax,'on')
c = plot(ax,[0 4],[3 3],'k-',DisplayName='基准');
hold(ax,'off')
disp([numel(g.String) isgraphics(c)])

%% 【10】 先用下格再用上格
t = [0 1 4]; y = [3 1 5];
u = [0 3]; v = [2 4];
f = figure; tl = tiledlayout(f,2,1);
q = nexttile(tl,2); b = plot(q,u,v,'r--s');
p = nexttile(tl,1); a = plot(p,t,y,'b-o');
r = nexttile(tl,2);
disp([a.Parent == p b.Parent == q r == q])
disp([xlim(p) xlim(q)])

%% 【11】 统一两幅图的范围
t = [0 1 4]; y = [3 1 5];
u = [0 3]; v = [2 4];
f = figure; tl = tiledlayout(f,2,1);
q = nexttile(tl,2); b = plot(q,u,v,'r--s');
p = nexttile(tl,1); a = plot(p,t,y,'b-o');
xlim(p,[0 4]); xlim(q,[0 4])
ylim(p,[0 6]); ylim(q,[0 6])
disp([xlim(p) xlim(q)])
disp([ylim(p) ylim(q)])

%% 【12】 只在上格打开叠画
t = [0 1 4]; y = [3 1 5];
u = [0 3]; v = [2 4];
f = figure; tl = tiledlayout(f,2,1);
p = nexttile(tl,1); a = plot(p,t,y,'b-o');
q = nexttile(tl,2); b = plot(q,u,v,'r--s');
hold(p,'on')
plot(p,[0 4],[3 3],'k-')
disp([ishold(p) ishold(q) isgraphics(a)])
hold(p,'off')

%% 【13】 只改工作区里的读数
t = [0 1 4]; y = [3 1 5];
f = figure; ax = axes(f);
a = plot(ax,t,y,'b-o');
y(2) = 4;
disp(y)
disp(a.YData)

%% 【14】 把新读数写回原曲线
t = [0 1 4]; y = [3 1 5];
f = figure; ax = axes(f);
a = plot(ax,t,y,'b-o'); old = a;
y(2) = 4;
a.YData = y;
disp([isgraphics(old) old == a])
disp(old.YData)
disp([a.LineStyle a.Marker])

%% 【15】 用同一批新读数重画
t = [0 1 4]; y = [3 1 5];
f = figure; ax = axes(f);
a = plot(ax,t,y,'b-o'); old = a;
y(2) = 4;
a = plot(ax,t,y,'b-o');
disp([isgraphics(old) isgraphics(a)])
disp(a.YData)
disp([a.LineStyle a.Marker])

%% 【16】 新点落在固定范围以外
u = [0 3]; v = [2 4];
f = figure; ax = axes(f);
b = plot(ax,u,v,'r--s');
xlim(ax,[0 4]); ylim(ax,[0 6])
u(end+1) = 5; v(end+1) = 1;
set(b,'XData',u,'YData',v)
disp([numel(b.XData) numel(b.YData)])
disp([b.XData(end) b.YData(end) xlim(ax)])

%% 【17】 恢复自动横轴范围
u = [0 3]; v = [2 4];
f = figure; ax = axes(f);
b = plot(ax,u,v,'r--s');
xlim(ax,[0 4]); ylim(ax,[0 6])
u(end+1) = 5; v(end+1) = 1;
set(b,'XData',u,'YData',v)
xlim(ax,'auto')
disp([numel(b.XData) numel(b.YData)])
disp([b.XData(end) b.YData(end) xlim(ax)])

%% 【18】 按甲乙顺序列出两路电流
t = [0 2 4]; A = [1 4 2]; B = [6 2 5];
f = figure; ax = axes(f);
b = plot(ax,t,B,'r--s'); hold(ax,'on')
a = plot(ax,t,A,'b-o'); hold(ax,'off')
g = legend(ax,[a b],'甲','乙');
disp([g.String{1} ' ' g.String{2}])
disp([a.YData(end) b.YData(end) ishold(ax)])

%% 【19】 分图后只给乙路补一帧
t = [0 2 4]; A = [1 4 2]; B = [6 2 5];
f = figure; tl = tiledlayout(f,2,1);
q = nexttile(tl,2); b = plot(q,t,B,'r--s');
p = nexttile(tl,1); a = plot(p,t,A,'b-o');
xlim(p,[0 6]); xlim(q,[0 6])
ylim(p,[0 8]); ylim(q,[0 8])
set(b,'XData',[t 6],'YData',[B 3])
disp([a.XData(end) a.YData(end) numel(a.YData)])
disp([b.XData(end) b.YData(end) numel(b.YData)])
