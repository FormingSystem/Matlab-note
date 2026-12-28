function fig = loop_lab(filename,heading,notes,number,visibility)
% 循环语句练习图窗。清单由各节入口指定，选择后先清空上次结果。
% SPDX-License-Identifier: Apache-2.0
    [parts,labels] = loop_sections(filename);
    assert(number<=numel(parts),'清单号超出本节范围。')
    assert(numel(notes)==numel(parts),'清单与读图提示数目不一致。')
    % 图窗按可用桌面整体缩放，离线导出用原尺寸。
    scale = 1;
    if strcmp(visibility,'on')
        screen = get(groot,'ScreenSize');
        scale = min([1,(screen(3)-64)/1600,(screen(4)-130)/900]);
    end
    box = @(r) round(scale*r);
    fig = uifigure('Visible','off','Name',['MATLAB　' heading], ...
        'Position',box([24 48 1600 900]),'Resize','off','Color','#ECF2F6');
    ui = 'Microsoft YaHei UI';
    ink = '#123149'; teal = '#006961'; white = '#FFFFFF';
    label([0 790 1600 110],'',1,ink,ink);
    label([34 814 392 65],heading,38,white,ink);
    label([427 820 138 49],'1　选清单',24,white,ink);
    pick = uidropdown(fig,'Items',labels,'ItemsData',1:numel(labels), ...
        'Value',number,'FontName',ui,'FontSize',26*scale,'Tag','section', ...
        'Position',box([574 813 636 64]),'ValueChangedFcn',@select);
    uibutton(fig,'Text','2　运行本例','FontName',ui,'FontWeight','bold', ...
        'FontSize',30*scale,'FontColor',white,'BackgroundColor','#B74709', ...
        'Position',box([1250 810 310 70]),'Tag','run','ButtonPushedFcn',@execute);
    label([32 158 743 602],'',1,white,white);
    label([799 158 769 602],'',1,white,white);
    label([60 676 670 63],['输入　 ' filename],29,ink,white);
    label([828 676 380 63],'3　核对 MATLAB 回显',29,teal,white);
    status = label([1275 679 270 54],'',23,teal,white);
    status.Tag = 'status';
    status.HorizontalAlignment = 'right';
    code = mono([60 178 689 491],'input');
    out = mono([828 178 714 491],'output');
    footer = label([34 22 1532 117],'',27,ink,fig.Color);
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
            'FontSize',30*scale,'FontColor',ink,'Text','', ...
            'Interpreter','none','VerticalAlignment','top','Tag',tag);
    end
    function select(~,~)
        code.Text = parts{pick.Value};
        out.Text = '';
        status.Text = '等待运行';
        footer.Text = '先预测循环次数和每轮取得的值，再单击右上角的“运行本例”。';
    end
    function execute(~,~)
        select();
        k = pick.Value;
        [~,result] = loop_run(parts{k});
        % disp 输出矩阵时，首行的前导空格也参与列对齐。
        out.Text = regexprep(result,'[\r\n]+$','');
        status.Text = '已运行';
        footer.Text = ['读图　' notes{k}];
    end
end
