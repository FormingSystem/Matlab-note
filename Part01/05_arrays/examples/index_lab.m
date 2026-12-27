function fig = index_lab(number,visibility)
% 运行 index_lab 或 index_lab(5)。从本章脚本读取清单，不需要额外工具箱。
% SPDX-License-Identifier: Apache-2.0
    arguments
        number (1,1) double {mustBeInteger,mustBePositive} = 1
        visibility (1,:) char {mustBeMember(visibility,{'on','off'})} = 'on'
    end
    [parts,labels] = index_sections();
    assert(number<=numel(parts),'清单号超出本节范围。')
    notes = {
        '第二帧乙通道的读数 28，同时出现在第二行和第二列。'
        '行号 3 出现两次。空选保留了两列，结果有零行。'
        '第一列数完才换列。第 4 项正好是乙通道的第一帧。'
        '把同一行下标给矩阵和列向量，比较 x 和 y 的方向。'
        '先看四个交点，再按编号 6、1 读出指定的两格。'
        '编号 7 算出第 3 列，原表却只有两列。'
        '第一列多了一格。原来第 4 项的 24 现在排第 5。'
        '给出四个数，还要看左边指定的是一块还是四个位置。'
        '逐格改写保留原类型。整表重新赋值后，检查 next。'
        '两个右值都从 10 起算。写到同一格时，后写的 15 留下。'
        '比较 A 与 B 的行数。注意没有写入读数的位置。'
        '只用了一行，下一帧应填第 2 行。追加却写到了第 3 行。'
        '先看第二行是否保留，再数每张表有几行、几列。'
        'B 只剩一行。再看从列向量 v 中删除一项后的方向。'
        'x 和 y 使用同一个 p。改变 p 的方向，哪一项会跟着变？'
        'y 的两个加数都加到旧值上，z 的第二次加法读到了新值。'
        '两格各验一个数，再检查其余四格是否保持原值。'
        '每行依次是帧号、通道号和读数。先看帧号，再看读数。'
    };
    % 以完整图窗为单位缩放。离线导出使用相同布局的原尺寸。
    scale = 1;
    if strcmp(visibility,'on')
        screen = get(groot,'ScreenSize');
        scale = min([1,(screen(3)-64)/1600,(screen(4)-130)/900]);
    end
    box = @(r) round(scale*r);
    fig = uifigure('Visible','off','Name','MATLAB　5.2 数组下标实验', ...
        'Position',box([24 48 1600 900]),'Resize','off','Color','#ECF2F6');
    ui = 'Microsoft YaHei UI';
    ink = '#123149'; teal = '#006961'; white = '#FFFFFF';
    label([0 790 1600 110],'',1,ink,ink);
    label([34 814 392 65],'5.2　数组下标实验',38,white,ink);
    label([427 820 138 49],'1　选清单',24,white,ink);
    pick = uidropdown(fig,'Items',labels,'ItemsData',1:numel(labels), ...
        'Value',number,'FontName',ui,'FontSize',26*scale,'Tag','section', ...
        'Position',box([574 813 636 64]),'ValueChangedFcn',@select);
    uibutton(fig,'Text','2　运行本例','FontName',ui,'FontWeight','bold', ...
        'FontSize',30*scale,'FontColor',white,'BackgroundColor','#B74709', ...
        'Position',box([1250 810 310 70]),'Tag','run','ButtonPushedFcn',@execute);
    label([32 158 743 602],'',1,white,white);
    label([799 158 769 602],'',1,white,white);
    label([60 676 670 63],'输入　 index_arrays.m',29,ink,white);
    label([828 676 380 63],'3　核对 MATLAB 回显',29,teal,white);
    status = label([1275 679 270 54],'',23,teal,white);
    status.HorizontalAlignment = 'right';
    input = mono([60 178 689 491],'input');
    output = mono([828 178 714 491],'output');
    hint = label([60 185 682 130],'',26,teal,white);
    hint.WordWrap = 'on';
    check = label([34 22 1532 117],'',27,ink,fig.Color);
    check.Tag = 'check';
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
        output.Text = regexprep(strtrim(result),'<a href="matlab:[^>]*>|</a>','');
        status.Text = '已运行';
        if isempty(issues)
            check.Text = ['读图　' notes{k}];
        else
            hint.Text = notes{k};
            check.FontColor = '#9A370D';
            msg = arrayfun(@(s) ['另试　' s.line '　　' s.message],issues,'UniformOutput',false);
            check.Text = strjoin(msg,newline);
            status.Text = '已运行，另试见下方';
        end
    end
end
