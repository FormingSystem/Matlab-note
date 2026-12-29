function F = crossings804(file)
% crossings804() 显示图窗。crossings804('交点.png') 同时导出完整的结果图。
% SPDX-License-Identifier: Apache-2.0
    arguments
        file (1,1) string = ""
    end
    y = @(x) (x-2).^2;
    r = @(x) y(x)-1;
    xRoot = [fzero(r,[0 2]) fzero(r,[2 4])];
    yRoot = y(xRoot);
    xCheck = [0 2 4];
    yCheck = y(xCheck);
    rCheck = r(xCheck);

    ink = [22 48 74]/255;
    blue = '#005EAA';
    orange = '#B2400A';
    gray = '#798D9E';
    name = '输入 x 取什么值，响应 y 才等于 1？';
    F = figure('Name',name,'NumberTitle','off','WindowStyle','normal', ...
        'ToolBar','none','MenuBar','none','Color','w','Visible','off', ...
        'Units','pixels','Position',[40 40 1280 720], ...
        'PaperUnits','inches','PaperPosition',[0 0 16 9], ...
        'DefaultTextFontName','Microsoft YaHei','DefaultTextColor',ink);
    ax = axes(F,'Position',[0 0 1 1],'Visible','off', ...
        'XLim',[-0.60 7.60],'YLim',[-1.05 5.95]);
    hold(ax,'on')
    text(ax,3.50,5.40,name,'HorizontalAlignment','center', ...
        'FontSize',28,'FontWeight','bold')

    % 两个坐标都无量纲。原点只标一次，箭头指向正方向。
    plot(ax,[0 0 4.39],[4.58 0 0],'Color',ink,'LineWidth',2,'Tag','axes')
    fill(ax,[4.38 4.38 4.53],[-0.08 0.08 0],ink,'EdgeColor','none','Tag','xArrow')
    fill(ax,[-0.055 0.055 0],[4.57 4.57 4.80],ink,'EdgeColor','none','Tag','yArrow')
    text(ax,4.48,-0.29,'x','FontSize',23,'FontWeight','bold')
    text(ax,0.10,4.67,'y','FontSize',23,'FontWeight','bold')
    text(ax,-0.11,-0.28,'0','HorizontalAlignment','right','FontSize',20)
    for k = 1:4
        plot(ax,[k k],[0 -0.07],'Color',ink,'LineWidth',1.6)
        text(ax,k,-0.28,num2str(k),'HorizontalAlignment','center','FontSize',20)
        plot(ax,[-0.05 0],[k k],'Color',ink,'LineWidth',1.6)
        text(ax,-0.12,k,num2str(k),'HorizontalAlignment','right','FontSize',20)
    end

    % 蓝线连接公式的取样点。交点单独求解，竖虚线仅供读横坐标。
    x = linspace(0,4,401);
    plot(ax,x,y(x),'Color',blue,'LineWidth',4,'Tag','response')
    text(ax,2,3.77,'y = (x − 2)²','HorizontalAlignment','center', ...
        'FontSize',24,'FontWeight','bold','Color',blue)
    plot(ax,[0 4],[1 1],'--','Color',orange,'LineWidth',3,'Tag','target')
    text(ax,2,1.37,'目标 y = 1','HorizontalAlignment','center', ...
        'FontSize',21,'FontWeight','bold','Color',orange)
    for k = 1:2
        plot(ax,[xRoot(k) xRoot(k)],[0 yRoot(k)],'--','Color',gray, ...
            'LineWidth',1.6,'Tag','guide')
        text(ax,xRoot(k)+0.38*(2*k-3),0.62,sprintf('(%g, %g)',xRoot(k),yRoot(k)), ...
            'HorizontalAlignment','center','FontSize',21,'Color',orange)
    end
    plot(ax,xRoot,yRoot,'o','Color','w','MarkerFaceColor',orange, ...
        'MarkerSize',16,'LineWidth',1.8,'Tag','crossings')
    plot(ax,xCheck,yCheck,'o','Color','w','MarkerFaceColor',blue, ...
        'MarkerSize',14,'LineWidth',1.8,'Tag','checks')
    text(ax,2,-0.73,'最低点 (2, 0)','HorizontalAlignment','center', ...
        'FontSize',20,'Color',blue)

    % 按 x 从小到大排三行，突出划分两个区间时共用的一行。
    text(ax,6.08,4.65,'残差 r = y − 1','HorizontalAlignment','center', ...
        'FontSize',23,'FontWeight','bold')
    fill(ax,[4.93 7.23 7.23 4.93],[2.76 2.76 3.26 3.26], ...
        [232 244 253]/255,'EdgeColor','none')
    col = [5.32 6.08 6.84];
    heading = {'x','y','r'};
    values = [xCheck; yCheck; rCheck];
    for j = 1:3
        text(ax,col(j),4.09,heading{j},'HorizontalAlignment','center', ...
            'FontSize',21,'FontWeight','bold')
        for k = 1:3
            label = strrep(num2str(values(j,k)),'-','−');
            text(ax,col(j),4.09-0.54*k,label,'HorizontalAlignment','center', ...
                'FontSize',21,'Tag',heading{j})
        end
    end
    plot(ax,[4.93 7.23],[3.82 3.82],'Color',gray,'LineWidth',1.4)
    plot(ax,[4.93 7.23],[2.20 2.20],'Color',gray,'LineWidth',1.4)
    text(ax,4.96,1.70,'整段两端的残差都是 3。','FontSize',20)
    text(ax,4.96,1.19,'分段后，每段两端的残差异号。','FontSize',20)
    for k = 1:2
        label = sprintf('[%g, %g] 内的根为 x = %g',xCheck(k),xCheck(k+1),xRoot(k));
        text(ax,4.96,0.99-0.63*k,label,'FontSize',21,'FontWeight','bold', ...
            'Color',orange,'Tag','solution')
    end
    if file ~= ""
        print(F,file,'-dpng','-r120')
    end
    F.Visible = 'on';
end
