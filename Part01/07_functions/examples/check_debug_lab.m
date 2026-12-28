function check_debug_lab(folder)
% 复验三种切换方式。给出尚不存在的目录时，另按插图序号导出完整图窗。
% SPDX-License-Identifier: Apache-2.0
    if nargin==0
        folder = '';
    end
    if ~isempty(folder)
        assert(~isfolder(folder) && ~isfile(folder),'请指定尚未使用的导出目录。')
        mkdir(folder)
    end
    items = debug_records();
    assert(numel(items)==15)
    fig = debug_lab(1,'off');
    cleanup = onCleanup(@() delete(fig));
    pick = findobj(fig,'Tag','record');
    prev = findobj(fig,'Tag','prev');
    next = findobj(fig,'Tag','next');
    assert(isequal(pick.Items(:),{items.label}.'))
    verify(1)
    for n = 1:numel(items)
        pick.Value = n;
        pick.ValueChangedFcn(pick,[]);
        verify(n)
        if ~isempty(folder)
            % 本节前三幅为桌面实拍，图窗从第四幅开始。
            png = fullfile(folder,sprintf('full%02d.png',n+3));
            for attempt = 1:3
                drawnow
                exportapp(fig,png)
                rgb = imread(png);
                % 高 DPI 下检查标题条两端，避免控件只占图窗左下角。
                edge = rgb(round(0.06*size(rgb,1)),round([0.01 0.99]*size(rgb,2)),1:3);
                fullWidth = all(abs(double(edge)-reshape([18 49 73],1,1,3))<16,'all');
                if fullWidth, break, end
            end
            assert(fullWidth,'%s 的标题栏未铺满导出图。',items(n).label)
        end
    end
    for n = numel(items)-1:-1:1
        prev.ButtonPushedFcn(prev,[]);
        verify(n)
    end
    for n = 2:numel(items)
        next.ButtonPushedFcn(next,[]);
        verify(n)
    end
    fprintf('DEBUG_LAB_OK records=%d\n',numel(items))

    function verify(index)
        item = items(index);
        assert(pick.Value==index)
        assert(strcmp(prev.Enable,'on')==(index>1))
        assert(strcmp(next.Enable,'on')==(index<numel(items)))
        check_text('file',['文件　' item.file]);
        check_text('line',sprintf('待执行　第 %d 行',item.line));
        source = splitlines(item.code);
        assert(numel(source)==5 && ismember(item.line,1:5))
        for j = 1:5
            row = check_text(['row' num2str(j)],sprintf(' %d  %s',j,source{j}));
            assert(numel(source{j})<=39)
            if j==item.line
                assert(isequal(row.FontColor,[1 1 1]) && row.BackgroundColor(2)<0.4)
            else
                assert(isequal(row.BackgroundColor,[1 1 1]) && row.FontColor(1)<0.2)
            end
        end
        check_text('stack',item.stack);
        check_text('call',item.input);
        check_text('values',item.values);
        check_text('note',['读图　' item.note]);
        check_size(item.stack,2,40)
        check_size(item.input,2,37)
        check_size(item.values,6,36)
    end
    function obj = check_text(tag,expected)
        obj = findobj(fig,'Tag',tag);
        assert(strcmp(obj.Text,expected),'第 %d 条记录的 %s 显示不符。',pick.Value,tag)
    end
end

function check_size(txt,height,width)
    lines = splitlines(txt);
    assert(numel(lines)<=height,'内容超过 %d 行。',height)
    for k = 1:numel(lines)
        line = lines{k};
        assert(numel(line)+nnz(double(line)>255)<=width,'内容过宽，请检查 %s。',line)
    end
end
