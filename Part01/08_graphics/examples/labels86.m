%% 【01】 给六毫库仑等高线补上轴名
x = [1 2 4 6]; y = [1 2 3];
[X,Y] = meshgrid(x,y); Z = X.*Y;
f = figure; ax = axes(f);
[M,h] = contour(ax,x,y,Z,[6 6]);
xlabel(ax,'电压 (V)'); ylabel(ax,'电容 (mF)')
title(ax,'电荷量 6 mC')
disp(ax.XLabel.String)
disp(ax.YLabel.String)
disp([h.LevelList Z(3,2)])

%% 【02】 把轴限和刻度分开设置
t = [0 200 600]; I = [1 3 7];
f = figure; ax = axes(f);
h = plot(ax,t,I,'b-o');
xlim(ax,[0 800]); ylim(ax,[0 8])
xticks(ax,0:200:800); yticks(ax,0:2:8)
xlabel(ax,'时间 (ms)'); ylabel(ax,'电流 (mA)')
disp(xlim(ax))
disp(xticks(ax))
disp(h.XData)

%% 【03】 改成秒的字样后读回数据
t = [0 200 600]; I = [1 3 7];
f = figure; ax = axes(f);
h = plot(ax,t,I,'b-o');
xlim(ax,[0 800]); xticks(ax,0:200:800)
xticklabels(ax,["0" "0.2" "0.4" "0.6" "0.8"])
xlabel(ax,'时间 (s)'); ylabel(ax,'电流 (mA)')
disp(xlim(ax))
disp(xticks(ax))
disp(h.XData)

%% 【04】 用秒作横坐标
t = [0 200 600]; I = [1 3 7];
s = t/1000;
f = figure; ax = axes(f);
h = plot(ax,s,I,'b-o');
xlim(ax,[0 0.8]); xticks(ax,0:0.2:0.8)
xlabel(ax,'时间 (s)'); ylabel(ax,'电流 (mA)')
disp(xlim(ax))
disp(xticks(ax))
disp(h.XData)

%% 【05】 分别恢复自动模式
t = [0 200 600]; I = [1 3 7];
f = figure; ax = axes(f); h = plot(ax,t,I,'b-o');
xlim(ax,[0 800]); xticks(ax,[0 400 800])
xticklabels(ax,["起点" "中间" "终点"])
xticklabels(ax,'auto')
disp(xticks(ax,'mode'))
xticks(ax,'auto'); xlim(ax,'auto')
xlabel(ax,'时间 (ms)'); ylabel(ax,'电流 (mA)')
disp([ax.XTickLabelMode ' ' ax.XTickMode])
disp(ax.XLimMode)

%% 【06】 在数据点旁放文字
t = [0 200 600]; I = [1 3 7];
f = figure; ax = axes(f);
h = plot(ax,t,I,'b-o');
xlim(ax,[0 800]); ylim(ax,[0 9])
xlabel(ax,'时间 (ms)'); ylabel(ax,'电流 (mA)')
a = text(ax,t(2),I(2),'  3 mA');
a.VerticalAlignment = 'top';
disp(a.Units)
disp(a.Position)

%% 【07】 标出参考时刻和阈值
t = [0 200 600]; I = [1 3 7];
f = figure; ax = axes(f);
plot(ax,t,I,'b-o')
xlim(ax,[0 800]); ylim(ax,[0 9])
xlabel(ax,'时间 (ms)'); ylabel(ax,'电流 (mA)')
a = xline(ax,200,':','200 ms');
b = yline(ax,5,'r--','5 mA');
disp([a.Value b.Value])

%% 【08】 找首次严格越限的记录
t = [0 200 600]; I = [1 3 7]; L = 5;
f = figure; ax = axes(f); plot(ax,t,I,'b-o')
xlim(ax,[0 800]); ylim(ax,[0 9])
xlabel(ax,'时间 (ms)'); ylabel(ax,'电流 (mA)')
yline(ax,L,'r--')
k = find(I > L,1);
if ~isempty(k)
    text(ax,t(k),I(k),'首笔超限  ', ...
        HorizontalAlignment='right')
    disp([k t(k) I(k)])
end

%% 【09】 求连线达到阈值的位置
t = [0 200 600]; I = [1 3 7]; L = 5;
p = (L-I(2))/(I(3)-I(2));
u = t(2)+p*(t(3)-t(2));
f = figure; ax = axes(f); plot(ax,t,I,'b-o')
xlim(ax,[0 800]); ylim(ax,[0 9])
xlabel(ax,'时间 (ms)'); ylabel(ax,'电流 (mA)')
a = xline(ax,u,':'); b = yline(ax,L,'r--');
text(ax,u,L,'  估计',VerticalAlignment='top')
disp([p a.Value b.Value])
disp(any(t == u))

%% 【10】 把线和文字一起换成秒
s = [0 200 600]/1000; I = [1 3 7]; L = 5;
u = s(2)+(L-I(2))/(I(3)-I(2))*(s(3)-s(2));
f = figure; ax = axes(f); h = plot(ax,s,I,'b-o');
xlim(ax,[0 0.8]); ylim(ax,[0 9])
xlabel(ax,'时间 (s)'); ylabel(ax,'电流 (mA)')
a = xline(ax,u,':'); yline(ax,L,'r--')
b = text(ax,s(3),I(3),'  实测');
disp(h.XData)
disp([a.Value b.Position(1)])

%% 【11】 导出一个带图例的坐标轴
f = figure; ax = axes(f);
plot(ax,[0 2 6],[1 3 7],'b-o',LineWidth=2)
xlabel(ax,'时间 (s)'); ylabel(ax,'电流 (mA)')
legend(ax,'甲路',Location='northwest')
ax.FontSize = 16;
png = [tempname '.png'];
exportgraphics(ax,png,Units='pixels', ...
    Width=1920,Height=1080)
d = imfinfo(png);
disp([d.Width d.Height])

%% 【12】 固定英寸数，设为 120 dpi
f = figure; ax = axes(f);
plot(ax,[0 2 6],[1 3 7],'b-o',LineWidth=2)
xlabel(ax,'时间 (s)'); ylabel(ax,'电流 (mA)')
ax.FontSize = 16;
png = [tempname '.png'];
exportgraphics(ax,png,Units='inches', ...
    Width=8,Height=4.5,Resolution=120)
d = imfinfo(png);
disp([d.Width d.Height])

%% 【13】 把分辨率提高一倍
f = figure; ax = axes(f);
plot(ax,[0 2 6],[1 3 7],'b-o',LineWidth=2)
xlabel(ax,'时间 (s)'); ylabel(ax,'电流 (mA)')
ax.FontSize = 16;
png = [tempname '.png'];
exportgraphics(ax,png,Units='inches', ...
    Width=8,Height=4.5,Resolution=240)
d = imfinfo(png);
disp([d.Width d.Height])

%% 【14】 双图中只导出乙路
t = [0 2 6]; A = [1 3 7]; B = [7 2 4];
f = figure; tl = tiledlayout(f,2,1);
a = nexttile(tl); plot(a,t,A,'b-o',LineWidth=2)
b = nexttile(tl); plot(b,t,B,'r-s',LineWidth=2)
ylabel(a,'甲 (mA)'); ylabel(b,'乙 (mA)')
xlabel(a,'时间 (s)'); xlabel(b,'时间 (s)')
a.FontSize = 15; b.FontSize = 15;
png = [tempname '.png'];
exportgraphics(b,png,Units='pixels', ...
    Width=1920,Height=1080)
d = imfinfo(png); disp([d.Width d.Height])

%% 【15】 把上下两图一起导出
t = [0 2 6]; A = [1 3 7]; B = [7 2 4];
f = figure; tl = tiledlayout(f,2,1);
a = nexttile(tl); plot(a,t,A,'b-o',LineWidth=2)
b = nexttile(tl); plot(b,t,B,'r-s',LineWidth=2)
ylabel(a,'甲 (mA)'); ylabel(b,'乙 (mA)')
xlabel(a,'时间 (s)'); xlabel(b,'时间 (s)')
a.FontSize = 15; b.FontSize = 15;
png = [tempname '.png'];
exportgraphics(tl,png,Units='pixels', ...
    Width=1920,Height=1080)
d = imfinfo(png); disp([d.Width d.Height])

%% 【16】 保存图窗再按标签找线
f = figure; ax = axes(f);
h = plot(ax,[0 2 6],[1 3 7],'b-o',Tag='A');
xlabel(ax,'时间 (s)'); ylabel(ax,'电流 (mA)')
file = [tempname '.fig'];
savefig(f,file)
g = openfig(file,'new');
b = findobj(g,Type='line',Tag='A');
disp([f == g numel(b)])
disp(b.YData)

%% 【17】 再次打开时复用原副本
f = figure; ax = axes(f);
plot(ax,[0 2 6],[1 3 7],'b-o',Tag='A')
xlabel(ax,'时间 (s)'); ylabel(ax,'电流 (mA)')
file = [tempname '.fig']; savefig(f,file)
g = openfig(file,'new');
b = findobj(g,Type='line',Tag='A');
b.YData(end) = 8;
q = openfig(file,'reuse');
c = findobj(q,Type='line',Tag='A');
disp([q == g c.YData(end)])

%% 【18】 另存修改并从两份文件读回
f = figure; ax = axes(f);
plot(ax,[0 2 6],[1 3 7],'b-o',Tag='A')
xlabel(ax,'时间 (s)'); ylabel(ax,'电流 (mA)')
file = [tempname '.fig']; savefig(f,file)
g = openfig(file,'new');
b = findobj(g,Type='line',Tag='A');
b.YData(end) = 8;
file2 = [tempname '.fig']; savefig(g,file2)
q = openfig(file,'new'); r = openfig(file2,'new');
c = findobj(q,Type='line',Tag='A');
e = findobj(r,Type='line',Tag='A');
disp([c.YData(end) e.YData(end)])

%% 【19】 达到阈值的记录算越限吗
t = [0 1 3 4]; I = [2 5 6 4]; L = 5;
f = figure; ax = axes(f); plot(ax,t,I,'b-o')
xlabel(ax,'时间 (s)'); ylabel(ax,'电流 (mA)')
ylim(ax,[0 8]); yline(ax,L,'r--')
j = find(I >= L,1); k = find(I > L,1);
disp([j t(j) I(j)])
disp([k t(k) I(k)])

%% 【20】 选错轴也能生成图片
t = [0 1 4]; A = [5 2 3]; B = [2 7 3];
f = figure; tl = tiledlayout(f,1,2);
a = nexttile(tl); plot(a,t,A,'b-o',LineWidth=2)
b = nexttile(tl); plot(b,t,B,'r-s',LineWidth=2)
title(a,'甲路'); title(b,'乙路')
xlabel(a,'时间 (s)'); xlabel(b,'时间 (s)')
ylabel(a,'电流 (mA)'); ylabel(b,'电流 (mA)')
a.FontSize = 14; b.FontSize = 14;
png = [tempname '.png'];
exportgraphics(a,png,Units='pixels', ...
    Width=1920,Height=1080)
d = imfinfo(png); disp([d.Width d.Height])

%% 【21】 改用乙路的轴句柄
t = [0 1 4]; A = [5 2 3]; B = [2 7 3];
f = figure; tl = tiledlayout(f,1,2);
a = nexttile(tl); plot(a,t,A,'b-o',LineWidth=2)
b = nexttile(tl); plot(b,t,B,'r-s',LineWidth=2)
title(a,'甲路'); title(b,'乙路')
xlabel(a,'时间 (s)'); xlabel(b,'时间 (s)')
ylabel(a,'电流 (mA)'); ylabel(b,'电流 (mA)')
a.FontSize = 14; b.FontSize = 14;
png = [tempname '.png'];
exportgraphics(b,png,Units='pixels', ...
    Width=1920,Height=1080)
d = imfinfo(png); disp([d.Width d.Height])

%% 【22】 导出左右两路的整幅布局
t = [0 1 4]; A = [5 2 3]; B = [2 7 3];
f = figure; tl = tiledlayout(f,1,2);
a = nexttile(tl); plot(a,t,A,'b-o',LineWidth=2)
b = nexttile(tl); plot(b,t,B,'r-s',LineWidth=2)
title(a,'甲路'); title(b,'乙路')
xlabel(a,'时间 (s)'); xlabel(b,'时间 (s)')
ylabel(a,'电流 (mA)'); ylabel(b,'电流 (mA)')
a.FontSize = 14; b.FontSize = 14;
png = [tempname '.png'];
exportgraphics(tl,png,Units='pixels', ...
    Width=1920,Height=1080)
d = imfinfo(png); disp([d.Width d.Height])

%% 【23】 重开双图，只改乙路
t = [0 1 4]; A = [5 2 3]; B = [2 7 3];
f = figure; tl = tiledlayout(f,1,2);
a = nexttile(tl); plot(a,t,A,'b-o',Tag='A')
b = nexttile(tl); plot(b,t,B,'r-s',Tag='B')
ylabel(a,'甲 (mA)'); ylabel(b,'乙 (mA)')
xlabel(a,'时间 (s)'); xlabel(b,'时间 (s)')
file = [tempname '.fig']; savefig(f,file)
g = openfig(file,'new');
u = findobj(g,Type='line',Tag='A');
v = findobj(g,Type='line',Tag='B');
v.YData(end) = 6;
disp([u.YData(end) v.YData(end)])
