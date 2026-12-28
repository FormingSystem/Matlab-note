function fig = function_lab(number,visibility)
% 运行 function_lab 或 function_lab(2)。选好清单，先读文件与调用，再单击“运行本例”。
% SPDX-License-Identifier: Apache-2.0
    arguments
        number (1,1) double {mustBeInteger,mustBePositive} = 1
        visibility (1,:) char {mustBeMember(visibility,{'on','off'})} = 'on'
    end
    cases = function_cases();
    assert(number<=numel(cases),'清单号超出本节范围。')
    % 桌面显示时让整窗适应可用空间，隐藏导出时保持原来的宽高。
    scale = 1;
    if strcmp(visibility,'on')
        screen = get(groot,'ScreenSize');
        scale = min([1,(screen(3)-64)/1600,(screen(4)-130)/900]);
    end
    box = @(r) round(scale*r);
    heading = '7.1　函数文件';
    fig = uifigure('Visible','off','Name',['MATLAB　' heading], ...
        'Position',box([24 48 1600 900]),'Resize','off','Color','#ECF2F6');
    ui = 'Microsoft YaHei UI';
    ink = '#123149'; teal = '#006961'; red = '#A02919'; white = '#FFFFFF';
    label([0 790 1600 110],'',1,ink,ink);
    label([34 814 387 65],heading,37,white,ink);
    label([427 820 138 49],'1　选清单',24,white,ink);
    pick = uidropdown(fig,'Items',{cases.label},'ItemsData',1:numel(cases), ...
        'Value',number,'FontName',ui,'FontSize',26*scale,'Tag','section', ...
        'Position',box([574 813 636 64]),'ValueChangedFcn',@select);
    uibutton(fig,'Text','2　运行本例','FontName',ui,'FontWeight','bold', ...
        'FontSize',30*scale,'FontColor',white,'BackgroundColor','#B74709', ...
        'Position',box([1250 810 310 70]),'Tag','run','ButtonPushedFcn',@execute);

    label([32 140 743 620],'',1,white,white);
    label([799 483 769 277],'',1,white,white);
    label([799 140 769 322],'',1,white,white);
    filename = label([60 685 689 60],'',29,ink,white);
    filename.Tag = 'file';
    code = mono([60 155 689 522],'source');
    label([828 685 714 60],'调用语句',29,ink,white);
    callText = mono([828 491 714 186],'call');
    label([828 391 420 60],'3　核对 MATLAB 回显',29,teal,white);
    status = label([1255 391 286 60],'',23,teal,white);
    status.Tag = 'status';
    status.HorizontalAlignment = 'right';
    out = mono([828 152 714 233],'output');
    footer = label([34 13 1532 114],'',27,ink,fig.Color);
    footer.Tag = 'check';
    footer.WordWrap = 'on';
    select();
    fig.Visible = visibility;

    function h = label(rect,txt,pt,fg,bg)
        h = uilabel(fig,'Position',box(rect),'Text',txt,'FontName',ui, ...
            'FontSize',max(1,pt*scale),'FontWeight','bold', ...
            'FontColor',fg,'BackgroundColor',bg,'Interpreter','none');
    end
    function h = mono(rect,tag)
        h = uilabel(fig,'Position',box(rect),'FontName','Consolas', ...
            'FontSize',29*scale,'FontColor',ink,'Text','', ...
            'Interpreter','none','VerticalAlignment','top','Tag',tag);
    end
    function select(~,~)
        item = cases(pick.Value);
        filename.Text = ['文件　' item.file];
        code.Text = item.source;
        callText.Text = item.call;
        out.Text = '';
        out.FontColor = ink;
        status.Text = '等待运行';
        status.FontColor = ink;
        footer.Text = '对照左边的文件和右上的调用语句，预测结果，再单击“运行本例”。';
    end
    function execute(~,~)
        select();
        item = cases(pick.Value);
        [result,id] = function_run(item.call);
        out.Text = result;
        if isempty(id)
            status.Text = '已运行';
            status.FontColor = teal;
        else
            status.Text = '调用报错';
            status.FontColor = red;
            out.FontColor = red;
        end
        footer.Text = ['读图　' item.note];
    end
end
