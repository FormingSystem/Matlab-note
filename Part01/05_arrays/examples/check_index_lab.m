function check_index_lab(folder)
% 在独立的图窗中核对 18 组回调。可选参数为新的导出目录。
% SPDX-License-Identifier: Apache-2.0
    if nargin
        assert(~isfolder(folder) && ~isfile(folder),'请指定尚未使用的导出目录。')
        mkdir(folder)
    end
    [parts,labels] = index_sections();
    fig = index_lab(1,'off');
    cleanup = onCleanup(@() delete(fig));
    pick = findobj(fig,'Tag','section');
    button = findobj(fig,'Tag','run');
    code = findobj(fig,'Tag','input');
    out = findobj(fig,'Tag','output');
    footer = findobj(fig,'Tag','check');
    assert(numel(labels)==18 && isequal(pick.Items(:),labels(:)))
    for n = 1:numel(labels)
        pick.Value = n;
        pick.ValueChangedFcn(pick,[]);
        assert(isempty(out.Text) && contains(code.Text,extractBefore([parts{n} newline],newline)))
        button.ButtonPushedFcn(button,[]);
        [~,result,errors] = index_run(parts{n});
        plain = regexprep(strtrim(result),'<a href="matlab:[^>]*>|</a>','');
        assert(strcmp(out.Text,plain))
        for k = 1:numel(errors)
            assert(contains(footer.Text,errors(k).line) && contains(footer.Text,errors(k).message))
        end
        if nargin
            drawnow
            exportapp(fig,fullfile(folder,sprintf('full%02d.png',n)))
        end
    end
    disp('INDEX_LAB_OK sections=18')
end
