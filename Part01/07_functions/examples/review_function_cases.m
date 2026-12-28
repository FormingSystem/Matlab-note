function cases = review_function_cases
% 将 章末每段调用与对应的读图提示配对。
% SPDX-License-Identifier: Apache-2.0
    cases = call_cases('function_review.m',review_function_notes());
end
