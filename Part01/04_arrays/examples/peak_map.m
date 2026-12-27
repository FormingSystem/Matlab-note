function peak_map
% 第 4 章章末练习　从筛选后的位置查回两次采到最大码的时刻。
% 运行后保留图窗，并将配图写入本章的 assets 目录。
% SPDX-License-Identifier: Apache-2.0

% 缓存先放所有时刻（秒），再放各帧的码值。只有 -1 表示故障。
buf = [0 1 4 8 0 -1 7 7];
D = reshape(buf,[],2);
ok = D(:,2) ~= -1;
id = find(ok);
v = D(ok,2);
hit = v == max(v);
rows = id(hit);
times = D(rows,1);
assert(isequal(id,[1;3;4]) && isequal(v,[0;7;7]))
assert(isequal(find(hit),[2;3]) && isequal([rows times],[3 4;4 8]))

% 让缓存的下标也按同一规则排成两列，核对每个数的来源。
slot = reshape(1:numel(buf),[],2);
assert(isequal(buf(slot),D) && isequal(slot(rows,2),[7;8]))
assert(isequal(slot(rows,1),[3;4]) && isequal(find(~ok),2))
disp('k   v(k)   id(k)   D(id(k),1) (s)')
disp([(1:numel(v)).' v id D(id,1)])

F = figure('Name','从最大码查回原帧和时刻','Color','w', ...
    'Units','normalized','Position',[0.04 0.08 0.92 0.84]);
ax = axes(F,'Position',[0 0 1 1],'XLim',[0 1920],'YLim',[0 1080], ...
    'YDir','reverse','Visible','off');
hold(ax,'on')
ink = [0.08 0.16 0.26];
slate = [0.26 0.34 0.44];
rule = [0.76 0.81 0.86];
blue = [0.02 0.29 0.56];
ochre = [0.64 0.22 0.02];
white = [1 1 1];
shades = [0.94 0.96 0.98;0.89 0.94 1;1 0.94 0.86];
tones = [slate;blue;ochre];

label(80,73,'两次采到最大码，分别在第几秒？',30,ink,'left')
label(1840,75,'D = reshape(buf,[],2)',25,blue,'right')
ruleAt(136)

% 上面按原传输次序排出 8 项。同一帧的时刻和码值相隔 4 个位置。
label(80,265,'buf 下标',22,slate,'left')
label(80,346,'存放的值',22,ink,'left')
x = [380 570 760 950 1180 1370 1560 1750];
label(mean(x(1:4)),198,'前四项是时刻（s）',22,ink)
label(mean(x(5:8)),198,'后四项是码值',22,ink)
% 未入选的帧用灰色。两峰各自的时刻和码值共用同一种颜色。
palette = ones(size(buf));
palette(slot(id,1)) = 1:numel(id);
palette(slot(id,2)) = 1:numel(id);
for j = 1:numel(buf)
    c = palette(j);
    label(x(j),265,sprintf('%d',j),22,tones(c,:))
    drawBlock(x(j),346,178,82,shades(c,:))
    label(x(j),346,sprintf('%d',buf(j)),26,tones(c,:))
end
label(960,451,'第 2 帧的码是 -1，去掉这一帧。第 1 帧的码是 0，保留这一帧。',22,ink)
ruleAt(509)

% 一行走完一次回查。筛选后的第 k 项来自原表的第 frame 行。
cx = [206 579 1034 1586];
w = [252 296 400 508];
head = {'筛选后的码','原帧号 id(k)','原表第 2 列','同一帧的时刻'};
for j = 1:numel(cx)
    label(cx(j),573,head{j},22,slate)
end
for k = 1:numel(v)
    y = 668 + 122*(k-1);
    frame = id(k);
    entries = {sprintf('v(%d) = %d',k,v(k)),sprintf('id(%d) = %d',k,frame), ...
        sprintf('D(%d,2) = buf(%d)',frame,slot(frame,2)), ...
        sprintf('D(%d,1) = buf(%d) = %d s',frame,slot(frame,1),D(frame,1))};
    for j = 1:numel(cx)
        bg = shades(k,:);
        fg = tones(k,:);
        if j == numel(cx) && hit(k)
            bg = tones(k,:);
            fg = white;
        end
        drawBlock(cx(j),y,w(j),100,bg)
        label(cx(j),y,entries{j},22,fg)
        if j < numel(cx)
            arrow(cx(j)+w(j)/2+14,cx(j+1)-w(j+1)/2-14,y,tones(k,:))
        end
    end
end
label(960,1023,sprintf('最大码 %d 出现在第 %d、%d 帧，对应的时刻是 %d s 和 %d s。', ...
    max(v),rows(1),rows(2),times(1),times(2)),23,ink)
hold(ax,'off')

out = fullfile(fileparts(mfilename('fullpath')),'..','assets','peak_map.png');
set(F,'PaperUnits','inches','PaperSize',[16 9],'PaperPosition',[0 0 16 9])
print(F,out,'-dpng','-r120')
info = imfinfo(out);
assert(info.Width==1920 && info.Height==1080)

    function ruleAt(y)
        plot(ax,[80 1840],[y y],'Color',rule,'LineWidth',1.6)
    end

    function drawBlock(x,y,width,height,color)
        rectangle(ax,'Position',[x-width/2 y-height/2 width height], ...
            'FaceColor',color,'EdgeColor','none')
    end

    function label(x,y,s,sz,color,align)
        if nargin < 6
            align = 'center';
        end
        text(ax,x,y,s,'Color',color,'FontName','Microsoft YaHei', ...
            'FontSize',sz,'Interpreter','none','HorizontalAlignment',align, ...
            'VerticalAlignment','middle')
    end

    function arrow(x0,x1,y,color)
        plot(ax,[x0 x1-23],[y y],'Color',color,'LineWidth',3.6)
        patch(ax,[x1 x1-24 x1-24],[y y-14 y+14],color,'EdgeColor','none')
    end
end
