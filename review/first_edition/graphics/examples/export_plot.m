% 电流记录为教学构造。时刻用秒，原码 -1 表示本帧读取失败。
% SPDX-License-Identifier: Apache-2.0
t = [0;1;2;3;5];
c = [1;3;-1;5;7];
ok = c ~= -1;
tv = t(ok);
im = 0.5*(c(ok)-1);

% 只画有效样本，不在缺测处连线。
F = figure('Color','w','Units','pixels','Position',[80 80 1280 720]);
ax = axes(F,'Position',[0.14 0.15 0.79 0.71]);
plot(ax,tv,im,'o','MarkerSize',14,'MarkerFaceColor',[0.02 0.39 0.46], ...
    'MarkerEdgeColor',[0.02 0.30 0.36])
set(ax,'XLim',[-0.3 5.3],'XTick',0:5,'YLim',[-0.25 3.25], ...
    'YTick',0:0.5:3,'FontSize',20)
grid(ax,'on')
xlabel(ax,'采样时刻 (s)')
ylabel(ax,'电流 (mA)')
title(ax,'五帧记录中的四个有效电流样本')

% 导出整幅图。每次运行都生成一个新文件名。
out = [tempname '.png'];
exportgraphics(F,out,'Units','pixels','Width',1920,'Height',1080, ...
    'PreserveAspectRatio','off','Padding','figure')
info = imfinfo(out);
[info.Width info.Height]
rgb = imread(out);
size(rgb)
