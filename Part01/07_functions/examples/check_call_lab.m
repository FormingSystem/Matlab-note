function check_call_lab(cases,openLab,heading,folder)
% 核对每次切换、运行及诊断的状态。指定导出目录时保存完整图窗。
% SPDX-License-Identifier: Apache-2.0
    if ~isempty(folder)
        assert(~isfolder(folder) && ~isfile(folder),'请指定尚未使用的导出目录。')
        mkdir(folder)
    end
    fig = openLab(1,'off');
    cleanup = onCleanup(@() delete(fig));
    assert(strcmp(fig.Name,['MATLAB　' heading]),'图窗标题与本节不符。')
    pick = findobj(fig,'Tag','section');
    button = findobj(fig,'Tag','run');
    filename = findobj(fig,'Tag','file');
    code = findobj(fig,'Tag','source');
    callText = findobj(fig,'Tag','call');
    out = findobj(fig,'Tag','output');
    status = findobj(fig,'Tag','status');
    footer = findobj(fig,'Tag','check');
    initialColor = out.FontColor;
    prompt = footer.Text;
    assert(isequal(pick.Items(:),{cases.label}.'))
    for n = 1:numel(cases)
        item = cases(n);
        pick.Value = n;
        pick.ValueChangedFcn(pick,[]);
        assert(strcmp(filename.Text,['文件　' item.file]))
        assert(strcmp(code.Text,item.source) && strcmp(callText.Text,item.call))
        assert(isempty(out.Text) && isequal(out.FontColor,initialColor))
        assert(strcmp(status.Text,'等待运行') && strcmp(footer.Text,prompt))
        button.ButtonPushedFcn(button,[]);
        [result,id] = function_run(item.call);
        % 逐字符比较，保留每行开头的空格和诊断标识。
        assert(strcmp(out.Text,result) && strcmp(footer.Text,['读图　' item.note]))
        assert(~contains(result,{'matlab:helpPopup','<a href=','</a>','<strong>','</strong>'}))
        if isempty(id)
            assert(strcmp(status.Text,'已运行') && isequal(out.FontColor,initialColor))
        else
            assert(strcmp(status.Text,'调用报错') && contains(out.Text,id))
            assert(~isequal(out.FontColor,initialColor) && isequal(out.FontColor,status.FontColor))
        end
        check_block(item.label,'文件',code.Text,13)
        check_block(item.label,'调用',callText.Text,5)
        check_block(item.label,'回显',out.Text,6)
        if ~isempty(folder)
            % 高 DPI 下首次导出可能只有左下角出现控件。标题条应跨到右上角。
            png = fullfile(folder,sprintf('full%02d.png',n));
            for attempt = 1:3
                drawnow
                exportapp(fig,png)
                rgb = imread(png);
                h = size(rgb,1);
                w = size(rgb,2);
                % 取深蓝标题条两端的内侧，避开文字、按钮和画布边缘。
                edge = rgb(round(0.06*h),round([0.01 0.99]*w),1:3);
                fullWidth = all(abs(double(edge)-reshape([18 49 73],1,1,3))<16,'all');
                if fullWidth, break, end
            end
            assert(fullWidth,'%s 导出图的标题栏未铺满，请检查图窗缩放。',item.label)
        end
    end
end

function check_block(name,kind,txt,limit)
    lines = splitlines(txt);
    assert(numel(lines)<=limit,'%s 的%s超过 %d 行。',name,kind,limit)
    % 预留中文和全角标点的宽度。实际字形与边缘还需核对导出图。
    for k = 1:numel(lines)
        line = lines{k};
        assert(numel(line)+nnz(double(line)>255)<=39, ...
            '%s 的%s第 %d 行超过 39 个半角字符的宽度。',name,kind,k)
    end
end
