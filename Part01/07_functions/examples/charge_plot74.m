function charge_plot74(png)
% 比较例 7.2 的两条理想充电曲线。只需基础 MATLAB，输入为双精度数，计算用秒，图面用毫秒。
% charge_plot74 显示图窗。charge_plot74('result.png') 另存整图，不覆盖已有文件。
% SPDX-License-Identifier: Apache-2.0
    if nargin == 1
        [~,~,ext] = fileparts(png);
        assert(strcmpi(ext,'.png') && ~isfile(png) && ~isfolder(png), ...
            '请指定未占用的 PNG 文件名。')
    end

    % 旧句柄保留第一次创建时的时间常数。换件后重算时间常数，再创建新句柄。
    V = 3.3;
    R = 1e3;
    C = 10e-6;
    tau = R*C;
    old = @(t) V.*(1 - exp(-t./tau));
    C = 20e-6;
    tau = R*C;
    fresh = @(t) V.*(1 - exp(-t./tau));

    % 读数和标记都来自相同的两个函数。每条曲线经过自己的一个时间常数时应等高。
    ms = 0:0.1:60;
    t = ms*1e-3;
    k = find(ms == 10,1);
    a = old(t);
    b = fresh(t);
    assert(a(1) == 0 && b(1) == 0 && all(a(2:end) > b(2:end)))
    assert(abs(a(k) - b(ms == 20)) < 1e-12)
    assert(isequal(round([a(k) b(k)],4),[2.0860 1.2984]))

    f = figure('Name','例 7.2　换电容后的充电电压','NumberTitle','off', ...
        'WindowStyle','normal','Visible','off','Color','w', ...
        'MenuBar','none','ToolBar','none','Units','pixels','Position',[60 60 1280 720]);
    if nargin == 1
        cleanup = onCleanup(@() close(f));
    end
    ink = [24 53 82]/255;
    blue = [33 89 158]/255;
    rust = [176 65 14]/255;
    face = 'Microsoft YaHei';
    ax = axes(f,'Position',[0.08 0.115 0.84 0.69],'FontName',face, ...
        'FontSize',19,'LineWidth',1.4,'Box','off','XColor',ink,'YColor',ink, ...
        'XLim',[0 64],'YLim',[0 3.6],'XTick',10:10:60,'YTick',0.5:0.5:3, ...
        'TickLength',[0.006 0.006],'GridAlpha',0.11,'TickDir','out');
    hold(ax,'on')
    grid(ax,'on')
    % 把轴名放在箭头旁，零刻度只在公共起点标一次。
    plot(ax,64,0,'>','Color',ink,'MarkerFaceColor',ink,'MarkerSize',13,'Clipping','off')
    plot(ax,0,3.6,'^','Color',ink,'MarkerFaceColor',ink,'MarkerSize',13,'Clipping','off')
    tag(-0.75,-0.16,'0',ink,'right')
    tag(1,3.75,'电容电压 v（V）',ink,'left')
    tag(66.1,0.25,'时间 t（ms）',ink,'right')
    title(ax,'换电容后，旧句柄仍按原来的时间常数计算', ...
        'Units','normalized','Position',[0.5 1.16 0],'FontName',face, ...
        'FontSize',27,'Color',ink)
    tag(63.9,3.75,'理想模型　电源 3.3 V　电阻 1 kΩ',ink,'right')

    % 同一横坐标处取两笔读数。细点线引到时间轴，实线短引线指明读数归属。
    x = ms(k);
    plot(ax,[x x],[0 a(k)],':','Color',ink,'LineWidth',1.8)
    p = plot(ax,ms,a,'-','Color',blue,'LineWidth',3.5);
    q = plot(ax,ms,b,'--','Color',rust,'LineWidth',3.5);
    plot(ax,[x 6],[a(k) 2.53],'Color',blue,'LineWidth',1.6)
    plot(ax,[x 14],[b(k) 0.90],'Color',rust,'LineWidth',1.6)
    plot(ax,x,a(k),'o','MarkerSize',12,'Color',blue,'MarkerFaceColor',blue)
    plot(ax,x,b(k),'s','MarkerSize',11,'Color',rust,'MarkerFaceColor',rust)
    plot(ax,0,0,'o','MarkerFaceColor','w','Color',ink,'LineWidth',2,'MarkerSize',9,'Clipping','off')
    tag(5.6,2.72,sprintf('%.4f V',a(k)),blue,'center')
    tag(14.5,0.86,sprintf('%.4f V',b(k)),rust,'left')
    legend(ax,[p q],{'  旧句柄　10 μF　τ = 10 ms　','  新句柄　20 μF　τ = 20 ms　'}, ...
        'Location','east','FontName',face,'FontSize',21,'TextColor',ink, ...
        'Box','on','Color','w','EdgeColor',[0.76 0.83 0.90])
    hold(ax,'off')
    if nargin == 0
        f.Visible = 'on';
    else
        % 16 英寸 × 9 英寸，整幅图以每英寸 120 像素输出。
        set(f,'PaperUnits','inches','PaperPosition',[0 0 16 9])
        print(f,png,'-dpng','-r120')
    end

    function tag(x,y,label,color,align)
        text(ax,x,y,label,'FontName',face,'FontSize',20,'FontWeight','bold', ...
            'Color',color,'HorizontalAlignment',align,'VerticalAlignment','middle', ...
            'BackgroundColor','w','Margin',1)
    end
end
