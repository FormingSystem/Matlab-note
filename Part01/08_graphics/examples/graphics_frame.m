function fig = graphics_frame(number,visibility,heading,filename,readCase,drawResult,notes)
% 图形章共用教学图窗。每节自行读取清单、复算并在右栏显示结果。
% SPDX-License-Identifier: Apache-2.0
    path = fullfile(fileparts(mfilename('fullpath')),filename);
    lines = readlines(path,'Encoding','UTF-8');
    titles = extractAfter(lines(startsWith(lines,"%% ")),"%% ");
    assert(numel(titles)==numel(notes),'请核对清单与读图说明。')
    scale = 1;
    if strcmp(visibility,'on')
        screen = get(groot,'ScreenSize');
        scale = min([1,(screen(3)-64)/1590,(screen(4)-130)/894]);
    end
    box = @(r) round(scale*r);
    ui = 'Microsoft YaHei UI';
    navy = '#123149'; teal = '#006961'; white = '#FFFFFF';
    fig = uifigure('Name',['MATLAB　' heading],'Visible','off', ...
        'Color','#ECF2F6','Position',box([24 48 1590 894]),'Resize','off');
    label([0 790 1590 104],'',1,navy,navy);
    label([33 806 332 72],heading,36,white,navy);
    label([402 814 157 55],'1　选清单',26,white,navy);
    pick = uidropdown(fig,'Items',cellstr(titles),'ItemsData',1:numel(titles), ...
        'Value',number,'FontName',ui,'FontSize',28*scale,'Tag','section', ...
        'Position',box([563 811 635 62]),'ValueChangedFcn',@select);
    uibutton(fig,'Text','2　运行本例','FontName',ui,'FontWeight','bold', ...
        'FontSize',30*scale,'FontColor',white,'BackgroundColor','#B74709', ...
        'Position',box([1234 807 323 70]),'Tag','run','ButtonPushedFcn',@execute);

    codePane = label([28 348 910 417],'',1,white,white);
    outPane = label([28 107 910 221],'',1,white,white);
    % 普通 axes 会排在标签之后，右栏用容器作底色，避免遮住坐标轴。
    graph = uipanel(fig,'Position',box([959 107 603 658]), ...
        'BackgroundColor',white,'BorderType','none');
    label([52 701 850 52],['清单　' filename],28,navy,white);
    source = mono([52 354 865 339],'source');
    outputTitle = label([52 268 620 52],'3　核对 MATLAB 回显',28,teal,white);
    status = label([700 268 210 52],'',26,teal,white);
    status.Tag = 'status';
    status.HorizontalAlignment = 'right';
    out = mono([52 111 865 154],'output');
    % 源码和回显合计 13 行，通常分别占 9 行和 4 行。
    divider = 0;
    label([982 701 555 52],'4　核对图形对象',28,teal,white);
    footer = label([33 10 1525 86],'',26,navy,fig.Color);
    footer.Tag = 'check';
    footer.WordWrap = 'on';
    view = struct('graph',graph,'scale',scale,'box',box,'label',@label, ...
        'titleBox',@titleBox,'ui',ui,'navy',navy,'white',white);
    select();
    fig.Visible = visibility;

    function h = label(rect,txt,pt,fg,bg)
        h = uilabel(fig,'Position',box(rect),'Text',txt,'FontName',ui, ...
            'FontSize',max(1,pt*scale),'FontWeight','bold', ...
            'FontColor',fg,'BackgroundColor',bg,'Interpreter','none');
    end
    function h = mono(rect,tag)
        h = uilabel(fig,'Position',box(rect),'FontName','Consolas', ...
            'FontSize',29*scale,'FontColor',navy,'Text','', ...
            'Interpreter','none','VerticalAlignment','top','Tag',tag);
    end
    function select(~,~)
        delete(findobj(fig,'Tag','result'))
        source.Text = readCase(pick.Value,'preview');
        % 超过 9 行的清单借用至多 3 行回显空间，字号不变。
        offset = round(37*scale*min(3,max(0,numel(splitlines(source.Text))-9)));
        if offset~=divider
            dy = offset-divider;
            codePane.Position = codePane.Position+[0 -dy 0 dy];
            source.Position = source.Position+[0 -dy 0 dy];
            outPane.Position = outPane.Position-[0 0 0 dy];
            outputTitle.Position = outputTitle.Position-[0 dy 0 0];
            status.Position = status.Position-[0 dy 0 0];
            out.Position = out.Position-[0 0 0 dy];
            divider = offset;
        end
        out.Text = '';
        status.Text = '等待运行';
        footer.Text = '先读左边的清单，判断图窗里会留下什么，再单击“运行本例”。';
    end
    function execute(~,~)
        select();
        n = pick.Value;
        [code,response,panels] = readCase(n);
        assert(strcmp(source.Text,code),'清单已变，请重新选择。')
        out.Text = response;
        status.Text = drawResult(view,n,panels,response);
        footer.Text = ['读图　' notes{n}];
    end
    function titleBox(rect,txt)
        h = label(rect,txt,26,navy,'#E2EDF3');
        h.HorizontalAlignment = 'center';
        h.Tag = 'result';
    end
end
