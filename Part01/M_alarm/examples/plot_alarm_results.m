function plot_alarm_results(folder)
% plot_alarm_results('figures') 用随书记录导出两幅结果图。请给出新目录名。
% SPDX-License-Identifier: Apache-2.0
    arguments
        folder (1,1) string {mustBeNonzeroLengthText}
    end
    assert(~isfile(folder) && ~isfolder(folder),'请指定尚未使用的目录。')
    home = fileparts(mfilename('fullpath'));
    logs = {readtable(fullfile(home,'raw.csv')), ...
            readtable(fullfile(home,'missing.xlsx'),'Sheet','Raw'), ...
            readtable(fullfile(home,'changed.csv'))};
    original = {[0 5;1 -1;2 6], [0 5;2 6], [0 5;1 5;2 6]};
    t = (0:2).';
    code = NaN(3,3);
    for j = 1:3
        T = logs{j};
        assert(isequal(T.Properties.VariableNames,{'time_s','code'}) && ...
            isequal([T.time_s T.code],original{j}),'第 %d 份文件与教材输入不符。',j)
        code(T.time_s+1,j) = T.code;
    end

    % 每列对应一次独立测试。缺行和故障都必须在曲线上留下断点。
    current = to_mA(code);
    high = current >= 2.5;
    pair = high(1:end-1,:) & high(2:end,:);
    assert(isequal(pair,logical([0 0 1;0 0 1])))
    first = t(find(pair(:,3),1)+1);
    assert(first==1 && code(2,1)==-1 && isnan(code(2,2)))

    % 增量归到右端时刻。遇到无效区间，连续段数归零。
    time = (0:4).';
    raw = [1;-1;3;5;7];
    x = to_mA(raw);
    step = diff(x);
    hit = diff(time)==1 & step>=1;
    count = zeros(size(time));
    for k = 1:numel(hit)
        if hit(k)
            count(k+1) = count(k)+1;
        end
    end
    assert(isequaln(x,[0.5;NaN;1.5;2.5;3.5]))
    assert(isequaln(step,[NaN;NaN;1;1]) && isequal(count,[0;0;0;1;2]))
    mkdir(folder)
    levels(folder,t,current,first)
    rises(folder,time,x,step,count)
end

function x = to_mA(code)
    valid = code>=1 & code<=7 & code==fix(code);
    x = NaN(size(code));
    x(valid) = 0.5*code(valid);
end

function levels(folder,t,current,first)
    [fig,c] = page('连续两帧达到门限，哪一次触发了报警？', ...
        '每秒采一帧。连续两帧均达到 2.5 mA 时，在后一秒报警。橙色虚线表示门限。');
    cleanup = onCleanup(@() delete(fig));
    names = {'甲　raw.csv','乙　missing.xlsx（Raw）','丙　changed.csv'};
    gap = {'故障码 −1','缺帧'};
    for j = 1:3
        ax = panel(fig,[0.076+0.318*(j-1) 0.245 0.255 0.47], ...
            [-0.22 2.22],[1.7 3.4],t,[2 2.5 3],c);
        title(ax,names{j},'FontSize',21,'Color',c.ink,'FontWeight','bold')
        xlabel(ax,'时间（s）')
        if j==1
            ylabel(ax,'电流（mA）')
        end
        plot(ax,ax.XLim,[2.5 2.5],'--','Color',c.orange,'LineWidth',2.3)
        samples(ax,t,current(:,j),c)
        if j<3
            plot(ax,[1 1],[2.16 3.12],':','Color',c.grey,'LineWidth',2)
            label(ax,1,1.89,gap{j},c.orange)
            label(ax,1,1.07,'实收未触发',c.ink)
        else
            ring(ax,first,current(t==first,j),c)
            plot(ax,[first first],[2.03 2.42],'Color',c.orange,'LineWidth',1.5)
            label(ax,first,1.89,'首次触发',c.orange)
            label(ax,1,1.07,sprintf('首报在 %d s',first),c.orange)
        end
    end
    save_page(fig,fullfile(folder,'alarm_21.png'))
end

function rises(folder,t,x,step,count)
    [fig,c] = page('连续两段增量达标，需要三个相邻的有效点', ...
        '相隔 1 s 的两个有效点，电流增加至少 1 mA 记一段。连续两段达标，在第二段右端首报。');
    cleanup = onCleanup(@() delete(fig));
    top = panel(fig,[0.12 0.49 0.82 0.31],[-0.25 4.25],[0 4.5],t,0.5:1:3.5,c);
    ylabel(top,'电流（mA）')
    samples(top,t,x,c)
    plot(top,[1 1],[0.25 3.75],':','Color',c.grey,'LineWidth',2)
    label(top,1,2,'故障码 −1',c.orange)
    for k = find(count>0).'
        label(top,t(k)-0.52,x(k)+0.47,sprintf('+%g mA',step(k-1)),c.blue)
    end
    bottom = panel(fig,[0.12 0.133 0.82 0.21],top.XLim,[-0.32 2.9],t,0:2,c);
    ylabel(bottom,'连续达标段数')
    xlabel(bottom,'时间（s）')
    stem(bottom,t,count,'filled','LineWidth',3,'MarkerSize',11, ...
        'Color',c.blue,'BaseValue',0,'ShowBaseLine','off')
    k = find(count==2,1);
    ring(bottom,t(k),count(k),c)
    label(bottom,0,0.85,'起点',c.ink)
    label(bottom,1,0.85,'中断',c.orange)
    label(bottom,2,0.85,'新起点',c.ink)
    label(bottom,3,1.85,'第 1 段完成',c.blue)
    label(bottom,4,2.77,'第 2 段完成，首报',c.orange)
    save_page(fig,fullfile(folder,'alarm_22.png'))
end

function [fig,c] = page(heading,subtitle)
    c.ink = '#183752';
    c.blue = '#006D84';
    c.orange = '#AC420B';
    c.grey = '#75889D';
    fig = figure('Visible','off','WindowStyle','normal','Color','w', ...
        'ToolBar','none','MenuBar','none','Units','pixels','Position',[40 40 1280 720], ...
        'PaperUnits','inches','PaperPosition',[0 0 16 9], ...
        'DefaultAxesFontName','Microsoft YaHei','DefaultTextFontName','Microsoft YaHei');
    words = axes(fig,'Position',[0 0 1 1],'Visible','off');
    text(words,0.5,0.928,heading,'FontSize',28,'FontWeight','bold', ...
        'HorizontalAlignment','center','Color',c.ink)
    text(words,0.5,0.855,subtitle,'FontSize',19,'HorizontalAlignment','center','Color',c.ink)
end

function ax = panel(fig,rect,horizontal,vertical,t,levels,c)
    ax = axes(fig,'Position',rect,'XLim',horizontal,'YLim',vertical, ...
        'XTick',t,'YTick',levels,'XColor',c.ink,'YColor',c.ink, ...
        'TickDir','out','TickLength',[0.009 0.009],'FontSize',17, ...
        'LineWidth',1.25,'GridAlpha',0.14,'Box','off');
    hold(ax,'on')
    grid(ax,'on')
end

function samples(ax,t,x,c)
    plot(ax,t,x,'-o','Color',c.blue,'LineWidth',3.2, ...
        'MarkerSize',11,'MarkerFaceColor',c.blue)
end

function ring(ax,t,x,c)
    plot(ax,t,x,'o','Color',c.orange,'LineWidth',2.6,'MarkerSize',24)
end

function label(ax,t,y,caption,color)
    text(ax,t,y,caption,'HorizontalAlignment','center','FontSize',18, ...
        'FontWeight','bold','Color',color,'BackgroundColor','w','Margin',1)
end

function save_page(fig,file)
    print(fig,file,'-dpng','-r120')
    info = imfinfo(file);
    assert(info.Width==1920 && info.Height==1080,'导出尺寸与 1920 × 1080 不符。')
end
