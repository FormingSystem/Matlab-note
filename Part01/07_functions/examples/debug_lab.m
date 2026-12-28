function fig = debug_lab(number,visibility)
% 运行 debug_lab(1)，用“选记录”或“上一条”“下一条”回看已采集的行前状态。
% SPDX-License-Identifier: Apache-2.0
    arguments
        number (1,1) double {mustBeInteger,mustBePositive} = 1
        visibility (1,:) char {mustBeMember(visibility,{'on','off'})} = 'on'
    end
    items = debug_records();
    assert(number<=numel(items),'记录编号超出本节范围。')
    scale = 1;
    if strcmp(visibility,'on')
        screen = get(groot,'ScreenSize');
        scale = min([1,(screen(3)-64)/1600,(screen(4)-130)/900]);
    end
    box = @(r) round(scale*r);
    heading = '7.6　行前记录回放';
    fig = uifigure('Visible','off','Name',['MATLAB　' heading], ...
        'Position',box([24 48 1600 900]),'Resize','off','Color','#ECF2F6');
    ui = 'Microsoft YaHei UI';
    ink = '#123149'; teal = '#006961'; white = '#FFFFFF'; orange = '#AD4109';
    label([0 790 1600 110],'',1,ink,ink);
    label([34 812 368 68],heading,36,white,ink);
    label([415 818 104 54],'选记录',27,white,ink);
    pick = uidropdown(fig,'Items',{items.label},'ItemsData',1:numel(items), ...
        'Value',number,'FontName',ui,'FontSize',26*scale,'Tag','record', ...
        'Position',box([524 812 612 66]),'ValueChangedFcn',@show);
    prev = button(1164,'上一条','prev',-1);
    next = button(1377,'下一条','next',1);

    label([32 140 808 620],'',1,white,white);
    filename = label([56 686 486 60],'',29,ink,white);
    filename.Tag = 'file';
    current = label([555 690 259 52],'',26,orange,white);
    current.HorizontalAlignment = 'right';
    current.Tag = 'line';
    rows = gobjects(5,1);
    for k = 1:numel(rows)
        rows(k) = mono([55 620-(k-1)*59 762 57],['row' num2str(k)]);
    end
    label([56 300 748 56],'调用栈（首行是当前函数）',28,teal,white);
    stack = mono([58 166 742 124],'stack');
    stack.VerticalAlignment = 'top';

    label([864 540 704 220],'',1,white,white);
    label([892 686 648 60],'调用',29,ink,white);
    callText = mono([892 558 648 120],'call');
    callText.VerticalAlignment = 'top';
    label([864 140 704 378],'',1,white,white);
    label([892 446 648 60],'本行执行前的变量',29,teal,white);
    values = mono([892 154 648 284],'values');
    values.VerticalAlignment = 'top';
    footer = label([34 12 1532 116],'',27,ink,fig.Color);
    footer.Tag = 'note';
    footer.WordWrap = 'on';
    show()
    fig.Visible = visibility;

    function h = label(rect,txt,pt,fg,bg)
        h = uilabel(fig,'Position',box(rect),'Text',txt,'FontName',ui, ...
            'FontSize',max(1,pt*scale),'FontWeight','bold', ...
            'FontColor',fg,'BackgroundColor',bg,'Interpreter','none');
    end
    function h = mono(rect,tag)
        h = uilabel(fig,'Position',box(rect),'FontName','Consolas', ...
            'FontSize',29*scale,'FontColor',ink,'Text','','Tag',tag, ...
            'Interpreter','none','BackgroundColor',white);
    end
    function h = button(x,txt,tag,step)
        h = uibutton(fig,'Text',txt,'Tag',tag,'FontName',ui,'FontWeight','bold', ...
            'FontSize',27*scale,'FontColor',white,'BackgroundColor',orange, ...
            'Position',box([x 812 189 66]),'ButtonPushedFcn',@(~,~) move(step));
    end
    function move(step)
        pick.Value = min(numel(items),max(1,pick.Value+step));
        show()
    end
    function show(~,~)
        item = items(pick.Value);
        prev.Enable = pick.Value>1;
        next.Enable = pick.Value<numel(items);
        filename.Text = ['文件　' item.file];
        current.Text = sprintf('待执行　第 %d 行',item.line);
        source = splitlines(item.code);
        for j = 1:numel(rows)
            rows(j).Text = sprintf(' %d  %s',j,source{j});
            if j==item.line
                rows(j).BackgroundColor = orange;
                rows(j).FontColor = white;
            else
                rows(j).BackgroundColor = white;
                rows(j).FontColor = ink;
            end
        end
        stack.Text = item.stack;
        callText.Text = item.input;
        values.Text = item.values;
        footer.Text = ['读图　' item.note];
    end
end
