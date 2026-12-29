function check_derivatives301(folder)
% 核对3.1的数值清单、函数图和两份日志。可选一个新的导出目录。
% SPDX-License-Identifier: Apache-2.0
    arguments
        folder (1,:) char = ''
    end
    numericDir = '';
    graphDir = '';
    if ~isempty(folder)
        assert(~isfile(folder) && ~isfolder(folder),'请指定尚未使用的导出目录。')
        [ok,message,id] = mkdir(folder);
        assert(ok && isempty(id),'无法新建导出目录。%s',message)
        numericDir = fullfile(folder,'numbers');
        graphDir = fullfile(folder,'graphs');
    end
    restore = derivatives301_path(); %#ok<NASGU>
    assets = fullfile(fileparts(fileparts(mfilename('fullpath'))),'assets');
    [blocks,~,logText] = check_rules301();
    matchLog(assets,'rules301',logText)
    assert(numel(blocks)==49)
    independentChecks(blocks)
    check_data_lab(@check_rules301,@rules301_lab,'rules301',numericDir)
    matchLog(assets,'graph301',check_graph301(graphDir))
    disp('DERIVATIVES301_OK')
end

function matchLog(assets,name,actual)
    saved = fileread(fullfile(assets,[name '.txt']),'Encoding','UTF-8');
    assert(~contains(actual,'<a href=') && strcmp(strrep(saved,sprintf('\r\n'),newline),actual), ...
        '%s 回显与随书日志不一致。',name)
end

function independentChecks(blocks)
    for i = 1:numel(blocks)
        verifyOne(blocks(i).code,i)
    end
end

function verifyOne(sourceR,numberR)
    % 先声明将按下标读取的数组名，避免被解析成同名函数。
    x = []; y = []; a = []; b = []; c = []; u = []; v = []; q = []; h = [];
    evalc(sourceR);
    switch numberR
        case 1
            assert(max(abs(q-(32+24*h+8*h.^2+h.^3)))<1e-11)
        case 2
            assert(isequal(d4,[-32 0 32]) && all(dc==0 & d1==1))
        case 3
            assert(isequal(good==bad,[true false false]))
        case 4
            assert(isequaln(u,[1/32 NaN -1/32]) && isequaln(v,[NaN NaN 1/4]))
        case 5
            assert(max(abs(r.^3-x))<1e-13 && df(3)==0 && isnan(dg(3)))
            assert(max(abs(dg(k).*r(k)-2/3))<1e-14)
        case 6
            assert(abs(z^3-a)<1e-13 && ~isreal(z) && r==-2)
        case 7
            assert(m==3 && T(2)==8 && N(2)==8 && abs((T(3)-8)*(N(3)-8)+1)<1e-14)
        case 8
            assert(all(u==0) && isequal(v,[-1 0 1]))
        case 9
            assert(isequal(v,[5 -1 23]) && isequal(v,w))
        case 10
            assert(isequal(v==u,[true false false]) && isequal(s,[1 13]))
        case 11
            assert(max(abs(a-[-2;0;2]))<1e-12 && max(abs(m))<1e-12)
        case 12
            assert(isequal(t(V==0),[1 3]) && isequal(A(V==0),[-6 6]))
        case 13
            assert(all(u<1 & v>1) && max(abs(w-1))<0.006)
        case 14
            assert(h(end)>0 && u(end)==0 && v(end)==1)
        case 15
            assert(abs(d(3))<1e-15 && abs(dd(3)-2)<1e-15)
        case 16
            assert(max(abs(polyval(c,z)))<1e-10 && numel(z)==3)
        case 17
            assert(isequal(k,[4 -23]) && all(err==0))
        case 39
            assert(max(abs(L-polyval(p,P)-[1 -2 1 0 -1 2 -1]))<1e-10)
            assert(max(abs(r-[0.6 -0.6]))<1e-11)
    end
end
