%% 【01】 把第八章开头的记录画成读数图
t = [0 2 5]; I = [4 6 8];
f = figure; ax = axes(f);
plot(ax,t,I,'b-o',LineWidth=2);
xlim(ax,[0 6]); ylim(ax,[0 10])
xlabel(ax,'时间 (ms)'); ylabel(ax,'电流 (mA)')
ax.FontSize = 16;
xticks(ax,0:6); yticks(ax,0:2:10)
grid(ax,'on')
pic = [tempname '.png'];
exportgraphics(ax,pic,Units='pixels',Width=1920,Height=1080)
d = imfinfo(pic);
disp([d.Width d.Height])

%% 【02】 查等高线穿过两条边的位置
x = [1 5 7]; y = [1 2];
[X,Y] = meshgrid(x,y);
Z = X.*Y;
f = figure; ax = axes(f);
[M,h] = contour(ax,x,y,Z,[4 4],LineWidth=2);
xlabel(ax,'电压 (V)'); ylabel(ax,'电容 (mF)')
title(ax,'电荷量等高线 (4 mC)')
ax.FontSize = 16;
xticks(ax,1:7); yticks(ax,1:0.25:2)
grid(ax,'on')
pic = [tempname '.png'];
exportgraphics(ax,pic,Units='pixels',Width=1920,Height=1080)
disp(Z)
disp(M)
disp([h.LevelList 3*1.5])
