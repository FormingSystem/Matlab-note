function fig = for_lab(number,visibility)
% 运行 for_lab 或 for_lab(2)。选择清单后单击“运行本例”。
% SPDX-License-Identifier: Apache-2.0
    arguments
        number (1,1) double {mustBeInteger,mustBePositive} = 1
        visibility (1,:) char {mustBeMember(visibility,{'on','off'})} = 'on'
    end
    [parts,labels] = loop_sections('for_loops.m');
    notes = {
        '左列是本轮取得的数，右列是加完后的和。循环外只显示一次总和 12。'
        '删去 disp，分号抑制赋值回显。循环结束后只显示总和 12。'
        '先更新和，再把新和加倍。只有最后的 24 参加循环外的加法。'
        '从 6 开始，每次减 2。最后取到 2，再减一次就越过下限 1。'
        '第一段没有可取的值。第二段起点就在终点上，执行一次。'
        '两行都是四个采样时刻，只有第二行含 1 秒。循环取的是第一行。'
        '第一列数轮次，第二列读数依次为 4、0、负 2、4。重复值也占一轮。'
        '横排三列，循环体执行三次。每轮的 v 都是一行一列。'
        '三行合成一列，只执行一次。一次显示三行，v 的尺寸是 3 × 1。'
        '前三行开头是轮号，中间是这一列的两个数，末尾是它们的和。'
        '零列时没有一轮。零行三列仍有三轮，每次取出的列是 0 × 1。'
        '两页共取六列。换成元胞后，每轮先显示类型，再显示格内的数。'
        '依次处理第 3、2、1 项。按原位置读结果，仍是 4、8、12。'
        '按帧向右加，得到一列 12、15。按路向下加，得到一行 5、9、13。'
        '中间的两个标记行中有三个零。最后两行才是逐格加倍的完整结果。'
        '右列已变成 9，左列最后一次取得的仍是进入循环时的 6。'
        '左列是本轮入口值，中列是改写后的值。末轮改成 15 后不再重新赋值。'
        '循环体没有执行。k 的尺寸变成 0 × 0，sample 保留初值 88。'
        '先累加，再改 v。末轮把 3 加入总和，再把 v 改成 6。'
        '只有第一列全部为正。若按单个元素数，正数共有三项。'
        '每行用第一路减第二路。保留中间的零，逐帧计算与整列相减一致。'
        '从右向左读，按原位置写。末行从左到右是各位置到末尾的和。'
    };
    assert(number<=numel(parts),'清单号超出本节范围。')
    assert(numel(notes)==numel(parts),'清单与读图提示数目不一致。')
    % 图窗按可用桌面整体缩放，离线导出用原尺寸。
    scale = 1;
    if strcmp(visibility,'on')
        screen = get(groot,'ScreenSize');
        scale = min([1,(screen(3)-64)/1600,(screen(4)-130)/900]);
    end
    box = @(r) round(scale*r);
    fig = uifigure('Visible','off','Name','MATLAB　6.1　for 语句', ...
        'Position',box([24 48 1600 900]),'Resize','off','Color','#ECF2F6');
    ui = 'Microsoft YaHei UI';
    ink = '#123149'; teal = '#006961'; white = '#FFFFFF';
    label([0 790 1600 110],'',1,ink,ink);
    label([34 814 392 65],'6.1　for 语句',38,white,ink);
    label([427 820 138 49],'1　选清单',24,white,ink);
    pick = uidropdown(fig,'Items',labels,'ItemsData',1:numel(labels), ...
        'Value',number,'FontName',ui,'FontSize',26*scale,'Tag','section', ...
        'Position',box([574 813 636 64]),'ValueChangedFcn',@select);
    uibutton(fig,'Text','2　运行本例','FontName',ui,'FontWeight','bold', ...
        'FontSize',30*scale,'FontColor',white,'BackgroundColor','#B74709', ...
        'Position',box([1250 810 310 70]),'Tag','run','ButtonPushedFcn',@execute);
    label([32 158 743 602],'',1,white,white);
    label([799 158 769 602],'',1,white,white);
    label([60 676 670 63],'输入　 for_loops.m',29,ink,white);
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
