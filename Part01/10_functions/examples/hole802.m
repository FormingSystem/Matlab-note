function F = hole802(file)
% hole802() 显示图窗。hole802('斜率.png') 同时导出完整的结果图。
% SPDX-License-Identifier: Apache-2.0
    arguments
        file (1,1) string = ""
    end
    xL = (-200:99)/100;
    xR = (101:300)/100;
    mL = (xL.^2-1)./(xL-1);
    mR = (xR.^2-1)./(xR-1);
    xCheck = [0 2];
    mCheck = (xCheck.^2-1)./(xCheck-1);

    ink = [22 48 74]/255;
    blue = '#005EAA';
    orange = '#B2400A';
    gray = '#798D9E';
    F = figure('Name','两点斜率与原式的定义域','NumberTitle','off', ...
        'WindowStyle','normal','ToolBar','none','MenuBar','none', ...
        'Color','w','Visible','off','Units','pixels','Position',[40 40 1280 720], ...
        'PaperUnits','inches','PaperPosition',[0 0 16 9], ...
        'DefaultTextFontName','Microsoft YaHei','DefaultTextColor',ink);
    ax = axes(F,'Position',[0 0 1 1],'Visible','off', ...
        'XLim',[-2.62 6.72],'YLim',[-1.59 5.91]);
    hold(ax,'on')
    text(ax,2.05,5.36,'约去 x − 1 后，原式能在 x = 1 处取值吗？', ...
        'HorizontalAlignment','center','FontSize',28,'FontWeight','bold')

    % 虚线只帮助读坐标。坐标轴在原点相交，正方向用箭头标出。
    for k = 1:3
        plot(ax,[0 k k],[k+1 k+1 0],'--','Color',gray,'LineWidth',1.4)
    end
    plot(ax,[-2 -2 0],[0 -1 -1],'--','Color',gray,'LineWidth',1.4)
    plot(ax,[-2.3 3.53],[0 0],'Color',ink,'LineWidth',2)
    plot(ax,[0 0],[-1.28 4.62],'Color',ink,'LineWidth',2)
    fill(ax,[3.51 3.51 3.70],[-0.09 0.09 0],ink,'EdgeColor','none')
    fill(ax,[-0.065 0.065 0],[4.60 4.60 4.85],ink,'EdgeColor','none')
    text(ax,3.61,-0.32,'x','FontSize',23,'FontWeight','bold')
    text(ax,0.12,4.69,'m','FontSize',23,'FontWeight','bold')
    text(ax,-0.13,-0.28,'0','HorizontalAlignment','right','FontSize',20)
    for k = [-2 -1 1 2 3]
        plot(ax,[k k],[0 -0.07],'Color',ink,'LineWidth',1.6)
        text(ax,k,-0.30,num2str(k),'HorizontalAlignment','center', ...
            'FontSize',20,'BackgroundColor','w','Margin',1)
    end
    for k = [-1 1 2 3 4]
        plot(ax,[-0.05 0],[k k],'Color',ink,'LineWidth',1.6)
        text(ax,-0.19,k,num2str(k),'HorizontalAlignment','right', ...
            'FontSize',20,'BackgroundColor','w','Margin',1)
    end

    % 左右两段单独作图，不让 plot 跨过排除点自动连线。
    plot(ax,xL,mL,'Color',blue,'LineWidth',4,'Tag','slopeLeft')
    plot(ax,xR,mR,'Color',blue,'LineWidth',4,'Tag','slopeRight')
    plot(ax,xCheck,mCheck,'o','Color','w','MarkerFaceColor',blue, ...
        'MarkerSize',16,'LineWidth',1.8,'Tag','checks')
    % 空心圈标出延拓才会补上的点，不把它算作原式的函数值。
    plot(ax,1,2,'o','Color',orange,'MarkerFaceColor','w', ...
        'MarkerSize',20,'LineWidth',3.6,'Tag','hole')

    text(ax,4.05,4.12,'两点斜率','FontSize',22,'FontWeight','bold')
    text(ax,4.05,3.62,'m = (x² − 1) / (x − 1)','FontSize',20)
    text(ax,4.05,3.14,'x ≠ 1 时，m = x + 1','FontSize',20)
    plot(ax,4.15,2.32,'o','Color',blue,'MarkerFaceColor',blue,'MarkerSize',13)
    text(ax,4.37,2.32,'原式有定义','FontSize',21,'FontWeight','bold','Color',blue)
    text(ax,4.37,1.82,'(0, 1) 和 (2, 3)','FontSize',20)
    plot(ax,4.15,0.98,'o','Color',orange,'MarkerFaceColor','w', ...
        'MarkerSize',16,'LineWidth',3.2)
    text(ax,4.37,0.98,'原式无定义','FontSize',21,'FontWeight','bold','Color',orange)
    text(ax,4.37,0.48,'x = 1 时分母为 0','FontSize',20)
    text(ax,4.37,-0.01,'延拓才补上 (1, 2)','FontSize',20)
    if file ~= ""
        print(F,file,'-dpng','-r120')
    end
    F.Visible = 'on';
end
