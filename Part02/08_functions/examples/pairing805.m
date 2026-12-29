function F = pairing805(file)
% pairing805() 显示图窗。pairing805('分压.png') 同时导出完整的结果图。
% SPDX-License-Identifier: Apache-2.0
    arguments
        file (1,1) string = ""
    end
    r = [500;1500;1000];
    a = [2000;1000;250];
    u = 5;
    f = @(r,a,u) u.*r./(a+r);
    paired = f(r,a,u);
    gridV = f(r,a.',u);

    ink = [22 48 74]/255;
    blue = '#005EAA';
    orange = '#B2400A';
    shade = [232 244 253]/255;
    name = '三组分压电阻，为什么会得到九个计算结果？';
    F = figure('Name',name,'NumberTitle','off','WindowStyle','normal', ...
        'ToolBar','none','MenuBar','none','Color','w','Visible','off', ...
        'Units','pixels','Position',[40 40 1280 720], ...
        'PaperUnits','inches','PaperPosition',[0 0 16 9], ...
        'DefaultTextFontName','Microsoft YaHei','DefaultTextColor',ink, ...
        'DefaultTextHorizontalAlignment','center','DefaultTextInterpreter','none');
    F.UserData = struct('r',r,'a',a,'u',u,'paired',paired,'gridV',gridV);
    ax = axes(F,'Position',[0 0 1 1],'Visible','off', ...
        'XLim',[0 1280],'YLim',[0 720],'YDir','reverse');
    hold(ax,'on')
    text(ax,640,45,name,'FontSize',28,'FontWeight','bold')
    text(ax,640,103,sprintf('电源 u = %g V　　输出电压 = u × r / (a + r)',u), ...
        'FontSize',21)

    left = [38 592];
    right = [648 1242];
    x = [84 204 356 516];
    col = [867 1017 1167];
    row = [370 438 506];
    text(ax,mean(left),165,'同一行配对　3 × 1','FontSize',24,'FontWeight','bold')
    text(ax,mean(right),165,'行列扩展　3 × 3','FontSize',24,'FontWeight','bold')
    text(ax,mean(left),213,'paired = f(r,a,u)','FontName','Consolas','FontSize',22)
    text(ax,mean(right),213,"gridV = f(r,a.',u)",'FontName','Consolas','FontSize',22)

    % 左表的电压列和右表的主对角线均为同一编号的两只电阻。
    rectangle(ax,'Position',[440 336 152 204],'FaceColor',shade,'EdgeColor','none')
    for k = 1:3
        rectangle(ax,'Position',[col(k)-75 row(k)-34 150 68], ...
            'FaceColor',shade,'EdgeColor','none')
    end
    rectangle(ax,'Position',[col(1)-75 row(2)-34 150 68], ...
        'FaceColor',[255 239 225]/255,'EdgeColor','none')
    for y = [252 336 540]
        plot(ax,left,[y y],'Color','#798D9E','LineWidth',1.4)
        plot(ax,right,[y y],'Color','#798D9E','LineWidth',1.4)
    end
    text(ax,x(1),294,'编号','FontSize',20)
    text(ax,x(2),294,{'下臂 r','(Ω)'},'FontSize',20)
    text(ax,x(3),294,{'上臂 a','(Ω)'},'FontSize',20)
    text(ax,x(4),294,{'电压','(V)'},'FontSize',20)
    text(ax,720,294,{'下臂 r','(Ω)'},'FontSize',20)
    text(ax,col(2),274,'上臂 a (Ω)','FontSize',20)
    for i = 1:3
        text(ax,x(1),row(i),num2str(i),'FontSize',21)
        text(ax,x(2),row(i),num2str(r(i)),'FontSize',21)
        text(ax,x(3),row(i),num2str(a(i)),'FontSize',21)
        text(ax,x(4),row(i),sprintf('%.4f',paired(i)),'FontSize',21, ...
            'FontWeight','bold','Color',blue,'Tag','paired','UserData',i)
        text(ax,720,row(i),num2str(r(i)),'FontSize',21,'Tag','lower')
        text(ax,col(i),314,num2str(a(i)),'FontSize',21,'Tag','upper')
        for j = 1:3
            cellText = text(ax,col(j),row(i),sprintf('%.4f',gridV(i,j)), ...
                'FontSize',21,'Tag','gridV','UserData',[i j]);
            if i == j
                set(cellText,'FontWeight','bold','Color',blue)
            elseif i == 2 && j == 1
                set(cellText,'FontWeight','bold','Color',orange)
            end
        end
    end
    text(ax,mean(left),588,'第 2 组　r(2) 与 a(2)','FontSize',21, ...
        'FontWeight','bold','Color',blue)
    text(ax,mean(right),588,'第 2 行第 1 列　r(2) 与 a(1)','FontSize',21, ...
        'FontWeight','bold','Color',orange)
    text(ax,mean(left),632,sprintf('%g × %g / (%g + %g) = %g V', ...
        u,r(2),a(2),r(2),paired(2)),'FontSize',20,'Color',blue)
    text(ax,mean(right),632,sprintf('%g × %g / (%g + %g) ≈ %.4f V', ...
        u,r(2),a(1),r(2),gridV(2,1)),'FontSize',20,'Color',orange)
    text(ax,640,683,'右表的九个电压均以 V 为单位，主对角线上的三个值与左表的电压逐项相同。', ...
        'FontSize',20)
    if file ~= ""
        print(F,file,'-dpng','-r120')
    end
    F.Visible = 'on';
end
