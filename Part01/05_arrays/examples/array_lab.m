function fig = array_lab(number,visibility,source,section,subject,notes)
% 每节使用自己的脚本和读图提示，选择、运行及回显共用同一套控件。
% SPDX-License-Identifier: Apache-2.0
    [parts,labels] = index_sections(source);
    assert(number<=numel(parts),'清单号超出本节范围。')
    assert(numel(notes)==numel(parts),'清单与读图提示数目不一致。')
    % 以完整图窗为单位缩放。离线导出使用相同布局的原尺寸。
    scale = 1;
    if strcmp(visibility,'on')
        screen = get(groot,'ScreenSize');
        scale = min([1,(screen(3)-64)/1600,(screen(4)-130)/900]);
    end
    box = @(r) round(scale*r);
    fig = uifigure('Visible','off','Name',['MATLAB　' section ' ' subject], ...
        'Position',box([24 48 1600 900]),'Resize','off','Color','#ECF2F6');
    ui = 'Microsoft YaHei UI';
    ink = '#123149'; teal = '#006961'; white = '#FFFFFF';
    label([0 790 1600 110],'',1,ink,ink);
    label([34 814 392 65],[section '　' subject],38,white,ink);
    label([427 820 138 49],'1　选清单',24,white,ink);
    pick = uidropdown(fig,'Items',labels,'ItemsData',1:numel(labels), ...
        'Value',number,'FontName',ui,'FontSize',26*scale,'Tag','section', ...
        'Position',box([574 813 636 64]),'ValueChangedFcn',@select);
    uibutton(fig,'Text','2　运行本例','FontName',ui,'FontWeight','bold', ...
        'FontSize',30*scale,'FontColor',white,'BackgroundColor','#B74709', ...
        'Position',box([1250 810 310 70]),'Tag','run','ButtonPushedFcn',@execute);
    label([32 158 743 602],'',1,white,white);
    label([799 158 769 602],'',1,white,white);
    label([60 676 670 63],['输入　 ' source],29,ink,white);
    label([828 676 380 63],'3　核对 MATLAB 回显',29,teal,white);
    status = label([1275 679 270 54],'',23,teal,white);
    status.HorizontalAlignment = 'right';
    input = mono([60 178 689 491],'input');
    output = mono([828 178 714 491],'output');
    hint = label([60 185 682 130],'',26,teal,white);
    hint.Tag = 'hint';
    hint.WordWrap = 'on';
    check = label([34 22 1532 117],'',27,ink,fig.Color);
    check.Tag = 'check';
    check.WordWrap = 'on';
    select();
    fig.Visible = visibility;

    function h = label(rect,txt,pt,fg,bg)
        h = uilabel(fig,'Position',box(rect),'Text',txt,'FontName',ui, ...
            'FontSize',max(1,pt*scale),'FontWeight','bold', ...
            'FontColor',fg,'BackgroundColor',bg,'Interpreter','none');
    end
    function h = mono(rect,tag)
        h = uilabel(fig,'Position',box(rect),'FontName','Consolas', ...
            'FontSize',30*scale,'FontColor',ink,'Text','', ...
            'Interpreter','none','VerticalAlignment','top','Tag',tag);
    end
    function select(~,~)
        k = pick.Value;
        input.Text = regexprep(parts{k},'(?m)\r?\n% 试错：[^\r\n]*','');
        output.Text = '';
        status.Text = '等待运行';
        hint.Visible = 'off';
        hint.Text = '';
        check.FontColor = ink;
        check.Text = '先预测位置、尺寸和结果，再单击右上角的“运行本例”。';
    end
    function execute(~,~)
        select();
        k = pick.Value;
        original = format;
        restore = onCleanup(@() format(original));
        [~,result,issues] = index_run(parts{k});
        % disp 的首行左侧也有列填充。去掉末尾换行，保留各行对齐所需的空格。
        result = regexprep(result,'[\r\n]+$','');
        output.Text = regexprep(result,'<a href="matlab:[^>]*>|</a>','');
        status.Text = '已运行';
        if isempty(issues)
            check.Text = ['读图　' notes{k}];
        else
            hint.Text = notes{k};
            % 提示占用输入区下部。超过九行时优先显示完整清单。
            if nnz(input.Text == newline) < 9
                hint.Visible = 'on';
            end
            check.FontColor = '#9A370D';
            msg = arrayfun(@(s) ['另试　' s.line '　　' s.message],issues,'UniformOutput',false);
            check.Text = strjoin(msg,newline);
            status.Text = '已运行，另试见下方';
        end
    end
end
