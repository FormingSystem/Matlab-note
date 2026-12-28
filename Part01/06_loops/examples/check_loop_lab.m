function check_loop_lab(filename,openLab,folder,expectedCount,logicalCases,doubleCases)
% 验证循环练习窗口的回调及回显，按需导出。
% SPDX-License-Identifier: Apache-2.0
    if ~isempty(folder)
        assert(~isfolder(folder) && ~isfile(folder),'请指定尚未使用的导出目录。')
        mkdir(folder)
    end
    [parts,labels] = loop_sections(filename);
    assert(numel(parts)==expectedCount)
    fig = openLab(1,'off');
    cleanup = onCleanup(@() delete(fig));
    pick = findobj(fig,'Tag','section');
    button = findobj(fig,'Tag','run');
    code = findobj(fig,'Tag','input');
    out = findobj(fig,'Tag','output');
    status = findobj(fig,'Tag','status');
    footer = findobj(fig,'Tag','check');
    assert(isequal(pick.Items(:),labels(:)))
    for n = 1:numel(parts)
        pick.Value = n;
        pick.ValueChangedFcn(pick,[]);
        assert(strcmp(code.Text,parts{n}) && isempty(out.Text))
        assert(strcmp(status.Text,'等待运行') && ~contains(footer.Text,'读图'))
        button.ButtonPushedFcn(button,[]);
        [~,result] = loop_run(parts{n});
        % 独立去掉末尾换行，保留首行前导空格参与逐字符比对。
        while ~isempty(result) && any(result(end)==[char(13) newline])
            result(end) = [];
        end
        assert(strcmp(out.Text,result) && strcmp(code.Text,parts{n}))
        assert(~contains(result,{'matlab:helpPopup','<a href=','</a>'}))
        if ismember(n,doubleCases)
            assert(contains(result,'double'))
        elseif ismember(n,logicalCases)
            assert(any(strcmp(strtrim(splitlines(result)),'logical')))
        end
        assert(strcmp(status.Text,'已运行') && startsWith(footer.Text,'读图　'))
        assert(numel(splitlines(parts{n}))<=13 && numel(splitlines(result))<=13, ...
            '%s 超出图窗可显示的行数，请选取关键回显。',labels{n})
        if ~isempty(folder)
            drawnow
            exportapp(fig,fullfile(folder,sprintf('full%02d.png',n)))
        end
    end
end
