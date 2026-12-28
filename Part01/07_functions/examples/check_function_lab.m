function check_function_lab(folder)
% 逐例检查图窗。指定尚不存在的目录时，另导出运行后的完整图窗。
% SPDX-License-Identifier: Apache-2.0
    if nargin==0
        folder = '';
    end
    if ~isempty(folder)
        assert(~isfolder(folder) && ~isfile(folder),'请指定尚未使用的导出目录。')
        mkdir(folder)
    end
    cases = function_cases();
    fig = function_lab(1,'off');
    cleanup = onCleanup(@() delete(fig));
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
            drawnow
            exportapp(fig,fullfile(folder,sprintf('full%02d.png',n)))
        end
    end
    fprintf('FUNCTION_LAB_OK sections=%d\n',numel(cases))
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
