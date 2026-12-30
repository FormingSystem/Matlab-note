function total = count_records13(n)
    validateattributes(n,{'double'},{'scalar','integer','>=',0,'<=',5})
    here = fileparts(mfilename('fullpath'));
    folder = fullfile(here,'slot_project','src','metrics');
    old = addpath(folder);
    restore = onCleanup(@() path(old));
    assert(strcmp(which('slot_total'),fullfile(folder,'slot_total.m')))
    total = slot_total(n);
end
% SPDX-License-Identifier: Apache-2.0
