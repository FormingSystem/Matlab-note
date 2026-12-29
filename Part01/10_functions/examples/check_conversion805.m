function check_conversion805(route,folder)
% check_conversion805('numeric') 无需符号工具箱。可另指定尚不存在的图窗导出目录。
% SPDX-License-Identifier: Apache-2.0
    arguments
        route (1,:) char {mustBeMember(route,{'numeric','symbolic'})}
        folder (1,:) char = ''
    end
    restore = inputs801_path(); %#ok<NASGU>
    here = fileparts(mfilename('fullpath'));
    if strcmp(route,'numeric')
        readCases = @check_manual805;
        openLab = @manual805_lab;
        name = 'manual805';
    else
        readCases = @check_convert805;
        openLab = @convert805_lab;
        name = 'convert805';
    end
    if strcmp(route,'symbolic')
        assert(isempty(assumptions),'请在没有已有假设的独立会话中复算。')
        initial = digits;
    end
    [~,~,actual] = readCases();
    logPath = fullfile(fileparts(here),'assets',[name '.txt']);
    published = fileread(logPath,'Encoding','UTF-8');
    assert(strcmp(strrep(published,sprintf('\r\n'),newline),actual), ...
        '%s 的实测日志与随书文本不符。',name)
    check_data_lab(readCases,openLab,name,folder)
    if strcmp(route,'numeric')
        checkManual()
    else
        assert(isempty(assumptions) && digits==initial)
        checkConversion()
        assert(isempty(assumptions) && digits==initial)
    end
    fprintf('CONVERSION805_OK %s\n',route)
end

function checkManual()
    cases = check_manual805();
    evalc(cases(3).code);
    expected = [1 5/3 10/3;15/7 3 30/7;5/3 5/2 4];
    assert(isequal(paired,[1;3;4]) && isequal(gridV,expected))
    assert(isequal(diag(gridV.'),paired) && gridV(2,1)~=gridV(1,2))
    evalc(cases(4).code);
    assert(isequal(size(bad),[3 1]) && bad(1)~=paired(1) && bad(3)==paired(3))
    evalc(cases(5).code);
    assert(all(closeV) && ~ok && ~allowed(3) && v(3)==4)
    evalc(cases(7).code);
    assert(isequal(v,[1;2;3]) && isequal(size(wrong),[3 3]))
    evalc(cases(8).code);
    assert(ok && isequal(p,[0.5;3;4]))
end

function checkConversion()
    cases = check_convert805();
    evalc(cases(2).code);
    assert(isequal(v,[1;3;4]) && isequal(v,w))
    evalc(cases(4).code);
    assert(isequal(x,[1;3;4]) && isequal(y,[1 3 4]))
    evalc(cases(5).code);
    assert(isequal(x,[1;3]) && abs(y(1)-1.25)<1e-12 && abs(y(2)-10/3)<1e-12)
    assert(isequal(rows(extra,5),x))
    evalc(cases(6).code);
    assert(isequal(v,[1;6;12]) && isequal(gridV,[1 2 3;3 6 9;4 8 12]))
    evalc(cases(7).code);
    assert(v==3 && abs(amps-0.002)<1e-12 && onlyV==3)
    evalc(cases(8).code);
    assert(isequal(size(x),[2 3]) && isequal(size(y),[6 1]))
    assert(isequal(y,[x(1,:).';x(2,:).']))
    startFolder = pwd;
    evalc(cases(9).code);
    assert(hit && isfile(fp9) && strcmp(startFolder,pwd))
    assert(v==3 && abs(amps-0.002)<1e-12)
    evalc(cases(12).code);
    assert(ok && isequal(X,[1;4;9]) && isequal(W,[2;4;6]))
end
