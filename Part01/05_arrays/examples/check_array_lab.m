function count = check_array_lab(openLab,source,folder)
% 逐项调用图窗回调，核对换题后的清空、输入、回显、诊断，并按需导出。
% SPDX-License-Identifier: Apache-2.0
    if ~isempty(folder)
        assert(~isfolder(folder) && ~isfile(folder),'请指定尚未使用的导出目录。')
        mkdir(folder)
    end
    [parts,labels] = index_sections(source);
    fig = openLab(1,'off');
    cleanup = onCleanup(@() delete(fig));
    pick = findobj(fig,'Tag','section');
    button = findobj(fig,'Tag','run');
    code = findobj(fig,'Tag','input');
    out = findobj(fig,'Tag','output');
    footer = findobj(fig,'Tag','check');
    hint = findobj(fig,'Tag','hint');
    count = numel(labels);
    assert(count>0 && isequal(pick.Items(:),labels(:)))
    for n = 1:count
        pick.Value = n;
        pick.ValueChangedFcn(pick,[]);
        expected = regexprep(parts{n},'(?m)\r?\n% 试错：[^\r\n]*','');
        assert(isempty(out.Text) && strcmp(code.Text,expected))
        assert(strcmp(hint.Visible,'off'))
        assert(~contains(footer.Text,'另试') && ~contains(footer.Text,'读图'))
        button.ButtonPushedFcn(button,[]);
        [~,result,errors] = index_run(parts{n});
        % 与显示端独立地从末尾去掉换行。首行空格参与逐字符比对。
        while ~isempty(result) && any(result(end)==[char(13) char(10)])
            result(end) = [];
        end
        plain = regexprep(result,'<a href="matlab:[^>]*>|</a>','');
        assert(strcmp(out.Text,plain))
        % 当前固定字号下，两栏各可完整显示 13 行。长行和页脚仍需对照导出图。
        assert(numel(splitlines(expected))<=13 && numel(splitlines(plain))<=13, ...
            '%s 超出图窗可显示的行数，请选取关键回显。',labels{n})
        showHint = ~isempty(errors) && nnz(expected == newline) < 9;
        assert(strcmp(code.Text,expected) && strcmp(hint.Visible,'on')==showHint)
        for k = 1:numel(errors)
            assert(contains(footer.Text,errors(k).line) && contains(footer.Text,errors(k).message))
        end
        if ~isempty(folder)
            drawnow
            exportapp(fig,fullfile(folder,sprintf('full%02d.png',n)))
        end
    end
end
