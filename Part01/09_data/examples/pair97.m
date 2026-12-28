function [T,rule,c,m] = pair97()
% 用两条记录建立新的临时文件，交给调用者回读和删除。
% SPDX-License-Identifier: Apache-2.0
    id = ["01";"02"];
    raw = ["02";"2"];
    rule.VperCode = 0.25;
    V = str2double(raw)*rule.VperCode;
    T = table(id,raw,V);
    b = tempname;
    c = [b '.csv'];
    m = [b '.mat'];
    writetable(T,c)
    save(m,'T','rule')
end
