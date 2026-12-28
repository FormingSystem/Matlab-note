% 独立复算 4.4 的十三段程序，与连续运行的回显和最终工作区对照。
% SPDX-License-Identifier: Apache-2.0
check_book_complex

function check_book_complex
    source = fullfile(fileparts(mfilename('fullpath')),'complex_numbers.m');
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
    disp('COMPLEX_OK sections=13')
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
            assert(isequal(s.sizes,[1 1; 1 2]))
            near([s.z s.same],[-4+3i -4+3i])
            near(s.pair,[-4 3])
        case 2
            near([s.literal s.product s.unit s.other],[2i 14 2i 16])
            assert(~isfield(s,'i') && ~isfield(s,'j'))
        case 3
            near([s.a s.b],[-4 3])
            near(s.parts,[0 0 0])
            assert(islogical(s.flags) && isequal(s.flags,[true false false]))
        case 4
            near([s.mirror s.opposite s.again],[-4-3i 4-3i -4+3i])
        case 5
            near([s.total s.second],[-2-2i 2-5i])
            near(s.xy,[-2 -2])
        case 6
            near([s.turn s.half s.square s.withConj],[-4+3i -3-4i -7+24i 25])
        case 7
            near([s.ratio s.top s.bottom s.check],[2.6+1.8i 13+9i 5 7+1i])
            near(s.ratio,s.top/s.bottom)
        case 8
            near([s.m s.phi s.d],[5 2.498091544796509 143.130102354156])
            near(s.byParts,[s.m s.d])
            near(s.bySlope,s.d-180)
        case 9
            near(s.axisRad,[0 pi])
            assert(s.raw==0 && isnan(s.phi))
            down = run_section(strrep(block,'z = 0;', 'z = -1i;'));
            near(down.phi,-pi/2)
            near(angle(complex(-2,-0)),-pi)
        case 10
            near([s.d1 s.d2],[1 -1]*(180-atand(0.1/4)))
            near(s.shortTurn,2*atand(0.1/4))
            near(s.delta,s.shortTurn-360)
        case 11
            near([s.byParts s.byExp],[s.z s.z])
            assert(s.gap==abs(s.byExp-s.z))
        case 12
            near([s.atZero s.wrong s.converted s.direct],[1 cos(90)+1i*sin(90) 1i 1i])
            assert(s.difference>0 && s.difference<1e-14)
        case 13
            near(s.mags,[5 5])
            near(s.degrees,-53.130102354156)
            near(s.measured,5*exp(-1i*53.13*pi/180))
            near(s.firstError,s.errors(1))
            assert(s.errors(1)>0 && s.errors(1)<1e-4 && s.errors(2)>7.99)
    end
end

function near(actual,expected)
    assert(isequal(size(actual),size(expected)))
    assert(all(abs(actual-expected)<1e-12,'all'))
end

function check_exercises
    disp('【R1】数字后面的 j')
    j = 3;
    first = 4 - 2j
    second = 4 - 2*j
    clear j
    near([first second],[4-2i -2])

    disp('【R2】相同的两次回显')
    z = 5i;
    same = [conj(z),-z]
    z = 1 + 5i;
    different = [conj(z),-z]
    near(same,[-5i -5i])
    near(different,[1-5i -1-5i])

    disp('【P1】从电压与电流求阻抗')
    U = 8 + 6i; I = 1 + 1i;
    if I == 0
        Z = NaN; back = NaN;
    else
        Z = U/I; back = Z*I;
    end
    Z
    back
    near([Z back],[7-1i 8+6i])

    disp('【P2】还原探头的位置')
    m = 8; d = 150;
    z = m*exp(1i*deg2rad(d))
    xy = [real(z),imag(z)]
    check = [abs(z),rad2deg(angle(z))]
    near(xy,[-4*sqrt(3) 4])
    near(check,[8 150])
end
