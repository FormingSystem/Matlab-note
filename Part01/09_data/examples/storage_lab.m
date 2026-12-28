function fig = storage_lab(number,visibility)
% 输入 storage_lab(1)，选好清单，预测回显，再单击“运行本例”。
% 左侧保留打开图窗时读入的源码。修改 records91.m 后请重新打开图窗。
% SPDX-License-Identifier: Apache-2.0
    arguments
        number (1,1) double {mustBeInteger,mustBePositive} = 1
        visibility (1,:) char {mustBeMember(visibility,{'on','off'})} = 'on'
    end
    blocks = check_records91();
    assert(number<=numel(blocks),'清单号超出本节范围。')
    scale = 1;
    if strcmp(visibility,'on')
        screen = get(groot,'ScreenSize');
        scale = min([1,(screen(3)-64)/1590,(screen(4)-130)/894]);
    end
    box = @(r) round(scale*r);
    ui = 'Microsoft YaHei UI';
    navy = '#123149'; teal = '#006961'; white = '#FFFFFF';
    fig = uifigure('Name','MATLAB　9.1　结构体与 MAT 文件','Visible','off', ...
        'Color','#ECF2F6','Position',box([24 48 1590 894]),'Resize','off');
    label([0 790 1590 104],'',1,navy,navy);
    label([32 806 389 72],'9.1　结构体与 MAT 文件',33,white,navy);
    label([443 814 132 55],'1　选清单',26,white,navy);
    pick = uidropdown(fig,'Items',{blocks.label},'ItemsData',1:numel(blocks), ...
        'Value',number,'FontName',ui,'FontSize',28*scale,'Tag','section', ...
        'Position',box([578 811 620 62]),'ValueChangedFcn',@select);
    uibutton(fig,'Text','2　运行本例','FontName',ui,'FontWeight','bold', ...
        'FontSize',30*scale,'FontColor',white,'BackgroundColor','#B74709', ...
        'Position',box([1234 807 323 70]),'Tag','run','ButtonPushedFcn',@execute);

    label([28 28 934 736],'',1,white,white);
    label([52 681 884 60],'清单　records91.m',30,navy,white);
    source = mono([52 50 884 610],'source');
    label([984 337 578 427],'',1,white,white);
    label([1006 681 350 60],'3　核对 MATLAB 回显',29,teal,white);
    status = label([1365 681 175 60],'',25,teal,white);
    status.Tag = 'status';
    status.HorizontalAlignment = 'right';
    out = mono([1006 357 534 303],'output');
    label([984 28 578 286],'',1,white,white);
    label([1006 236 534 60],'4　对照清单读结果',29,teal,white);
    note = label([1006 42 534 185],'',28,navy,white);
    note.Tag = 'check';
    note.VerticalAlignment = 'top';
    note.WordWrap = 'on';
    select();
    fig.Visible = visibility;

    function h = label(rect,txt,pt,fg,bg)
        h = uilabel(fig,'Position',box(rect),'Text',txt,'FontName',ui, ...
            'FontSize',max(1,pt*scale),'FontWeight','bold', ...
            'FontColor',fg,'BackgroundColor',bg,'Interpreter','none');
    end
    function h = mono(rect,tag)
        h = uilabel(fig,'Position',box(rect),'FontName','Consolas', ...
            'FontSize',30*scale,'FontColor',navy,'Text','', ...
            'Interpreter','none','VerticalAlignment','top','Tag',tag);
    end
    function select(~,~)
        source.Text = blocks(pick.Value).code;
        out.Text = '';
        status.Text = '等待运行';
        status.FontColor = navy;
        note.Text = '先读左侧代码，预测每条 disp 语句会显示什么，再单击“运行本例”。';
    end
    function execute(~,~)
        select();
        % 只执行左侧正在显示的这一节，每次从独立工作区开始。
        try
            out.Text = run_record_block(source.Text);
            status.Text = '已运行';
            status.FontColor = teal;
            note.Text = blocks(pick.Value).note;
        catch problem
            status.Text = '运行失败';
            status.FontColor = '#A02919';
            note.Text = '请查看命令窗口中的错误信息。修改清单后，重新打开图窗。';
            rethrow(problem)
        end
    end
end
