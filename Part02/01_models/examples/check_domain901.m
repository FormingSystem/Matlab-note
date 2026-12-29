function check_domain901(folder)
% 在独立练习会话中核对 17 段数值清单和 7 段函数图。可选一个新的导出目录。
% SPDX-License-Identifier: Apache-2.0
    arguments
        folder (1,:) char = ''
    end
    numericDir = '';
    curveDir = '';
    if ~isempty(folder)
        assert(~isfile(folder) && ~isfolder(folder),'请选择新文件夹。')
        mkdir(folder)
        numericDir = fullfile(folder,'values');
        curveDir = fullfile(folder,'curves');
    end
    here = fileparts(mfilename('fullpath'));
    restore = domain901_path(); %#ok<NASGU>
    [blocks,~,text] = check_values901();
    matchLog(here,'values901',text)
    check_data_lab(@check_values901,@values901_lab,'values901',numericDir)
    matchLog(here,'curves901',check_curves901(curveDir))
    checkNumbers(blocks)
    disp('DOMAIN901_OK')
end

function matchLog(here,name,actual)
    p = fullfile(fileparts(here),'assets',[name '.txt']);
    saved = fileread(p,'Encoding','UTF-8');
    assert(~contains(actual,'<a href=') && strcmp(strrep(saved,sprintf('\r\n'),newline),actual), ...
        '%s 回显与正文记录不一致。',name)
end

function checkNumbers(blocks)
    evalc(blocks(1).code);
    assert(isequal(allowed,logical([1 1 1 0])) && isequal(v,[0 3 10/3 4]))
    assert(isinf(V(-1000)) && V(-1000)<0)
    evalc(blocks(2).code);
    assert(isequal(f([2;3]),[4;9]) && isequal(c([2;3]),[3;3]))
    evalc(blocks(4).code);
    assert(isequaln(y,[NaN 0 -1 NaN sqrt(3)]))
    evalc(blocks(5).code);
    assert(isnan(bad(2)) && isreal(y) && all(isnan(y(1:2))))
    evalc(blocks(8).code);
    assert(isequaln(y,[5 3 1 NaN]))
    evalc(blocks(10).code);
    assert(~isequal(g(f(x)),x) && isequal(f(g(y)),y))
    evalc(blocks(11).code);
    assert(isequal(ok,logical([0 1 1 1 0])) && all(isnan(t(~ok))))
    assert(all(abs(t(ok)-[4 2*log(2) 0])<=1e-12))
    evalc(blocks(13).code);
    assert(all(y==0) && all(f(z)==1))
    evalc(blocks(14).code);
    assert(isequal(ok,logical([0 1 1 1 0 0])))
    assert(all(isnan(y(~ok))) && abs(y(4)-sqrt(2))<=1e-12)
    evalc(blocks(15).code);
    assert(isequal(x,[2 0 -6]) && isequal(g(x),[3 2 1]))
    evalc(blocks(16).code);
    assert(isequal(good,x) && isequal(f(bad),y) && any(bad>1))
    evalc(blocks(17).code);
    assert(isequal(ok,logical([1 1 1 0 0])) && all(isnan(t(~ok))))
    assert(all(abs(t(ok)-[0 3*log(2) 6])<=1e-12))
end
