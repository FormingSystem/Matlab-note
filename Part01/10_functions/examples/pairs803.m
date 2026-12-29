function F = pairs803(file)
% pairs803() 显示图窗。pairs803('配对.png') 同时导出完整的结果图。
% SPDX-License-Identifier: Apache-2.0
    arguments
        file (1,1) string = ""
    end
    syms u c
    E = u*c;
    U = [2 3 4];
    I = [4 2 5];
    W = subs(E,{u,c},{U,I});
    P = double(W);

    frame = 1:3;
    ink = [22 48 74]/255;
    blue = '#005EAA';
    orange = '#B2400A';
    name = '两组同步采样的逐点配对';
    F = figure('Name',name,'NumberTitle','off','WindowStyle','normal', ...
        'ToolBar','none','MenuBar','none','Color','w','Visible','off', ...
        'Units','pixels','Position',[40 40 1280 720], ...
        'PaperUnits','inches','PaperPosition',[0 0 16 9], ...
        'DefaultTextFontName','Microsoft YaHei','DefaultTextColor',ink);
    ax = axes(F,'Position',[0 0 1 1],'Visible','off', ...
        'XLim',[-0.70 6.10],'YLim',[-11 32]);
    hold(ax,'on')
    text(ax,2.70,28.7,name,'HorizontalAlignment','center', ...
        'FontSize',28,'FontWeight','bold')

    % 帧号、两行输入和功率点按列对齐。浅蓝底标出右侧验算的一列。
    shade = [232 244 253]/255;
    fill(ax,[1.68 2.32 2.32 1.68],[-9.4 -9.4 9.4 9.4],shade,'EdgeColor','none')
    for y = 5:5:20
        plot(ax,[0 frame(end)],[y y],'Color','#CFDCE6','LineWidth',1)
        text(ax,-0.12,y,num2str(y),'HorizontalAlignment','right','FontSize',20)
    end
    plot(ax,[0 0 3.58],[22.3 0 0],'Color',ink,'LineWidth',2)
    fill(ax,[-0.045 0.045 0],[22.2 22.2 23.4],ink,'EdgeColor','none')
    fill(ax,[3.57 3.57 3.68],[-0.50 0.50 0],ink,'EdgeColor','none')
    text(ax,0.12,22.9,'功率 (mW)','FontSize',22,'FontWeight','bold')
    text(ax,-0.12,0,'0','HorizontalAlignment','right','FontSize',20)
    text(ax,3.63,-1.8,'帧号 k','HorizontalAlignment','center', ...
        'FontSize',20,'FontWeight','bold')
    text(ax,0.30,-4.9,'电压 U (V)','HorizontalAlignment','right','FontSize',20)
    text(ax,0.30,-8.0,'电流 I (mA)','HorizontalAlignment','right','FontSize',20)
    for k = frame
        plot(ax,[k k],[0 P(k)],'--','Color','#798D9E','LineWidth',1.6)
        text(ax,k,-1.8,num2str(k),'HorizontalAlignment','center','FontSize',20)
        text(ax,k,-4.9,num2str(U(k)),'HorizontalAlignment','center', ...
            'FontSize',22,'Tag','voltage')
        text(ax,k,-8.0,num2str(I(k)),'HorizontalAlignment','center', ...
            'FontSize',22,'Tag','current')
        text(ax,k+0.11,P(k),num2str(P(k)), ...
            'FontSize',23,'FontWeight','bold','Color',blue)
    end
    % 只画三个计算点，不在帧间连线。
    plot(ax,frame,P,'o','MarkerSize',16,'LineWidth',1.8, ...
        'MarkerFaceColor',blue,'Color','w','Tag','power')

    text(ax,4.02,22.9,'同一帧的两项相乘','FontSize',23,'FontWeight','bold')
    text(ax,4.02,18.8,'第 2 帧','FontSize',21,'FontWeight','bold','Color',blue)
    text(ax,4.02,15.7,'U(2) × I(2)','FontSize',22)
    text(ax,4.02,12.6,sprintf('%g V × %g mA = %g mW',U(2),I(2),P(2)), ...
        'FontSize',22,'FontWeight','bold','Color',blue,'Tag','matched')
    text(ax,4.02,7.6,'误取第 1 帧的电流','FontSize',21,'FontWeight','bold', ...
        'Color',orange)
    text(ax,4.02,4.5,'U(2) × I(1)','FontSize',22)
    text(ax,4.02,1.4,sprintf('%g V × %g mA = %g mW',U(2),I(1),U(2)*I(1)), ...
        'FontSize',22,'FontWeight','bold','Color',orange,'Tag','mismatched')
    text(ax,4.02,-4.9,'这两项来自不同帧，','FontSize',20)
    text(ax,4.02,-8.0,'乘积不能代表第 2 帧的功率。','FontSize',20)
    if file ~= ""
        print(F,file,'-dpng','-r120')
    end
    F.Visible = 'on';
end
