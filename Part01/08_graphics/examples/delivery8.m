% 两次独立绘图，各写一份 PNG，横轴按真实毫秒定位。
id = 41:45; t = [0 2 3 6 8]; L = 5;
B = [5 7 0 NaN 4];
png1 = [tempname '.png']; png2 = [tempname '.png'];
for trial = 1:2
    if trial == 1
        A = [2 NaN 8 5 9]; png = png1;
    else
        A = [2 8 NaN 5 9]; png = png2;
    end
    Y = [A; B];
    f = figure;
    tl = tiledlayout(f,2,1);
    disp(trial)
    for row = 1:2
        I = Y(row,:);
        ok = isfinite(I);
        z = interp1(t(ok),I(ok),t,'linear',NaN);
        est = ~ok & isfinite(z);
        k = find(ok & (I > L),1);
        ax = nexttile(tl);
        h = plot(ax,t,I,'b-o',t(est),z(est),'rd',LineWidth=2);
        xlim(ax,[-1 9]); ylim(ax,[-1 11])
        xticks(ax,t)
        xlabel(ax,'时间 (ms)'); ylabel(ax,'电流 (mA)')
        ax.FontSize = 14;
        yline(ax,L,'k--')
        legend(ax,h,'观测','估计',Location='eastoutside')
        if row == 1
            name = '甲路';
        else
            name = '乙路';
        end
        disp([row id(est) t(est) z(est)])
        if isempty(k)
            title(ax,[name ' 无越限记录'])
        else
            title(ax,[name ' 首笔越限为第 ' num2str(id(k)) ' 帧'])
            text(ax,t(k),I(k),'  首报',FontSize=14,VerticalAlignment='bottom')
            disp([row id(k) t(k) I(k)])
        end
    end
    exportgraphics(tl,png,Units='pixels',Width=1920,Height=1080)
    d = imfinfo(png);
    disp([d.Width d.Height])
end
