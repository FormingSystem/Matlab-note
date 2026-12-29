function F = compare801(file)
% compare801() 显示图窗。compare801('对照.png') 同时导出完整的结果图。
% SPDX-License-Identifier: Apache-2.0
    arguments
        file (1,1) string = ""
    end
    t = linspace(0,2,201);
    a = t.^2/3;
    b = 2*t/3;

    % 两端是给定记录。只用公式在中间时刻求值。
    record = [0 0; 2 4/3];
    mid = find(t==1);
    ink = [22 48 74]/255;
    blue = '#005EAA';
    orange = '#B2400A';
    guide = '#798D9E';
    F = figure('Name','两点之间的电流','NumberTitle','off','WindowStyle','normal', ...
        'ToolBar','none','MenuBar','none','Color','w','Visible','off', ...
        'Units','pixels','Position',[40 40 1280 720], ...
        'PaperUnits','inches','PaperPosition',[0 0 16 9], ...
        'DefaultTextFontName','Microsoft YaHei','DefaultTextColor',ink);
    ax = axes(F,'Position',[0 0 1 1],'Visible','off', ...
        'XLim',[-0.24 3.49],'YLim',[-0.22 1.88]);
    hold(ax,'on')
    text(ax,1.625,1.72,'只知道两端的电流，能确定第 1 秒的值吗？', ...
        'HorizontalAlignment','center','FontSize',28,'FontWeight','bold')

    % 辅助线、箭头和文字都用同一套数据坐标。
    plot(ax,[0 1 1],[b(mid) b(mid) 0],'--','Color',guide,'LineWidth',1.6)
    plot(ax,[0 1],[a(mid) a(mid)],'--','Color',guide,'LineWidth',1.6)
    plot(ax,[0 2 2],[4/3 4/3 0],'--','Color',guide,'LineWidth',1.6)
    plot(ax,[0 0 2.31],[1.50 0 0],'Color',ink,'LineWidth',2.2)
    fill(ax,[2.30 2.30 2.37],[-0.025 0.025 0],ink,'EdgeColor','none')
    fill(ax,[-0.025 0.025 0],[1.49 1.49 1.56],ink,'EdgeColor','none')
    text(ax,0.055,1.51,'i (mA)','FontSize',22,'FontWeight','bold')
    text(ax,2.33,-0.096,'t (s)','HorizontalAlignment','center', ...
        'FontSize',22,'FontWeight','bold')
    text(ax,-0.055,-0.087,'0','HorizontalAlignment','right','FontSize',20)
    text(ax,[1 2],[-0.09 -0.09],{'1','2'},'HorizontalAlignment','center','FontSize',20)
    text(ax,[-0.052 -0.052 -0.052],[1/3 2/3 4/3],{'1/3','2/3','4/3'}, ...
        'HorizontalAlignment','right','FontSize',20)

    plot(ax,t,a,'-','LineWidth',4,'Color',blue,'Tag','curveA')
    plot(ax,t,b,'-','LineWidth',4,'Color',orange,'Tag','curveB')
    plot(ax,record(:,1),record(:,2),'o','Color','w','MarkerFaceColor',ink, ...
        'LineWidth',1.8,'MarkerSize',15,'Tag','records')
    plot(ax,1,a(mid),'o','Color','w','MarkerFaceColor',blue, ...
        'LineWidth',1.8,'MarkerSize',15,'Tag','midA')
    plot(ax,1,b(mid),'d','Color','w','MarkerFaceColor',orange, ...
        'LineWidth',1.8,'MarkerSize',16,'Tag','midB')

    % 右侧图例的颜色和标记与图上第 1 秒处相同。
    text(ax,2.52,1.33,'给定的两条记录','FontSize',20,'FontWeight','bold')
    plot(ax,2.57,1.16,'o','MarkerFaceColor',ink,'Color',ink,'MarkerSize',12)
    text(ax,2.67,1.16,'0 s 与 2 s','FontSize',20)
    text(ax,2.52,0.90,'第 1 秒的计算值','FontSize',20,'FontWeight','bold')
    plot(ax,2.57,0.72,'o','MarkerFaceColor',blue,'Color',blue,'MarkerSize',12)
    text(ax,2.67,0.72,'甲   i = t² / 3','FontSize',21,'Color',blue)
    text(ax,2.67,0.57,'1/3 mA','FontSize',23,'Color',blue,'FontWeight','bold')
    plot(ax,2.57,0.34,'d','MarkerFaceColor',orange,'Color',orange,'MarkerSize',13)
    text(ax,2.67,0.34,'乙   i = 2t / 3','FontSize',21,'Color',orange)
    text(ax,2.67,0.19,'2/3 mA','FontSize',23,'Color',orange,'FontWeight','bold')
    if file ~= ""
        print(F,file,'-dpng','-r120')
    end
    F.Visible = 'on';
end
