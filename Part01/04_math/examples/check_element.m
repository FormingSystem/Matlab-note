% 独立复算 4.5 的十三段程序，与连续运行的回显和最终工作区对照。
% SPDX-License-Identifier: Apache-2.0
check_book_element

function check_book_element
    source = fullfile(fileparts(mfilename('fullpath')),'element_ops.m');
    script = fileread(source,'Encoding','UTF-8');
    [labels,parts] = regexp(script,'(?m)^%% [^\r\n]*\r?\n','match','split');
    assert(numel(labels)==13 && isempty(strtrim(parts{1})))
    combined = '';
    finalValues = struct();
    for k = 1:numel(labels)
        title = strtrim(labels{k}(4:end));
        assert(startsWith(title,sprintf('【%02d】',k)))
        [s,transcript] = run_section(parts{k+1});
        check_values(k,s,parts{k+1})
        fprintf('%s\n%s\n\n',title,strtrim(transcript))
        combined = [combined transcript]; %#ok<AGROW>
        % 重名变量以最后一次赋值为准，其余变量应保留原值。
        names = fieldnames(s);
        for j = 1:numel(names)
            finalValues.(names{j}) = s.(names{j});
        end
    end
    [actual,output] = run_section('',source);
    assert(isequaln(orderfields(actual),orderfields(finalValues)))
    assert(strcmp(regexprep(combined,'\s+',' '),regexprep(output,'\s+',' ')))
    check_exercises
    disp('ELEMENT_OK sections=13')
end

function [data,transcript] = run_section(block,source)
    format short
    format compact
    if nargin==2
        transcript = evalc('run(source)');
    else
        transcript = evalc(block);
    end
    % 一次性读出变量，避免采集过程向清单工作区写入新变量。
    names = setdiff(who,{'block','source','transcript'});
    data = cell2struct(eval(['{' strjoin(names,',') '}']),names,2);
    assert(all(structfun(@(v) isa(v,'double') || islogical(v),data)))
end


function check_values(k,s,block)
    switch k
        case 1
            near(s.u,[1 1i -1i])
            near(s.z,[2 3i -5i])
            near(s.shape,[1 3])
            near(s.second,3i)
        case 2
            near(s.net,[2 4 8])
            near(s.y,[4 12 32])
            near(s.wrong,[5 14 35])
            near(s.back,s.raw)
        case 3
            near(s.one,[6 12 21])
            near(s.same,s.one)
            near(s.each,[6 8 35])
            assert_throws(@() s.x*s.g,'MATLAB:innerdim')
            % 只改右侧时，行乘列给内积。只改左侧时，两种写法都给同一张表。
            xCol = [2; 4; 7]; gCol = [3; 2; 5];
            near(s.x*gCol,49)
            near(s.x.*gCol,[6 12 21; 4 8 14; 10 20 35])
            near(xCol*s.g,[6 4 10; 12 8 20; 21 14 35])
            near(xCol.*s.g,xCol*s.g)
        case 4
            near(s.right,[3 2])
            near(s.left,[1/3 1/2])
            near(s.flipped,s.left)
            near(s.invB,[0.5 0.25])
            assert(isequaln(s.edge,[3 0 NaN]) && isequaln(s.other,[Inf 0 NaN]))
        case 5
            near(s.pair,[3 3])
            near(s.common,3)
            near(s.sizes,[1 2; 1 1])
            near(s.first,s.a)
            near(s.second,s.a)
            alt = run_section(strrep(block,'[6 12]','[6 8]'));
            near(alt.pair,[3 2])
            near(alt.common,2.2)
            near(alt.second,[4.4 8.8])
        case 6
            near(s.squares,[4 9 16])
            near(s.powers,[8 4 1])
            near(s.paired,[8 9 1])
            near(s.neg,-s.squares)
            near(s.pos,s.squares)
        case 7
            assert(~isfield(s,'bad'))
            assert_throws(@() s.x^2,'MATLAB:mpower:notScalarAndSquareMatrix')
            near(s.sq,[25 169])
            near(s.radius,[5 13])
            near(s.check,13)
        case 8
            near(s.inputs,[2 1; 1 3])
            near(s.G,[6 12 21; 10 20 35])
            near(s.shape,[2 3])
            near([s.cell23 s.byHand],[35 35])
            % 固定增益列，把读数也写成列，第一维的 2 和 3 不兼容。
            assert_throws(@() s.g.*[2; 4; 7],'MATLAB:sizeDimensionsMustMatch')
        case 9
            assert(~isfield(s,'bad'))
            assert_throws(@() [3 5].*s.x,'MATLAB:sizeDimensionsMustMatch')
            near(s.paired,[6 20 14])
            near(s.shape,[1 3])
        case 10
            near(s.rootsOfX,[3 1 4 2])
            near(s.peak,16)
            near(s.sizes,[1 4; 1 4; 1 1])
        case 11
            near(s.y,[6 8])
            near(s.swapped,[4 12])
            near(s.shape,[1 2])
        case 12
            near(s.gridOut,[6 12; 4 8])
            near(s.chosen,[6 8])
            near(s.shape,[2 2])
        case 13
            near([s.total s.check],[14 14])
            near(s.shape,[1 1])
    end
end

function assert_throws(f,id)
    try
        f();
    catch err
        assert(strcmp(err.identifier,id),'实际错误标识为 %s',err.identifier)
        return
    end
    error('预期操作失败，实际成功。')
end

function near(actual,expected)
    assert(isequal(size(actual),size(expected)))
    assert(all(abs(actual-expected)<1e-12,'all'))
end

function check_exercises
    disp('【R1】除法和乘方的次序')
    a = [2 4]; b = [8 12];
    r = a .\ b.^2
    q = (a .\ b).^2
    near(r,[32 36])
    near(q,[16 9])

    disp('【R2】找回原来的两项')
    h = [8; 12; 16]; v = [2 4];
    t = h ./ v
    picked = t(3,2)
    near(t,[4 2; 6 3; 8 4])
    near(picked,4)
    assert_throws(@() [8 12 16]./v,'MATLAB:sizeDimensionsMustMatch')

    disp('【P1】两个相同的比值')
    u = [6 15]; ref = [2 5];
    score = (u ./ ref).^2
    wrong = (u / ref)^2
    shapes = [size(score); size(wrong)]
    u = [6 10];
    again = (u ./ ref).^2
    near(score,[9 9])
    near(wrong,9)
    near(shapes,[1 2; 1 1])
    near(again,[9 4])

    disp('【P2】试算三档电阻的功率')
    V = [2 4]; R = [100; 200; 400];
    W = V.^2 ./ R
    shape = size(W)
    verify = 4^2/200
    near(W,[0.04 0.16; 0.02 0.08; 0.01 0.04])
    near(shape,[3 2])
    near(verify,W(2,2))
end
