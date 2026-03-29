function outputMFValues = evalOutputMFs(ruleStrengths, RuleParams)
%evalOutputMFs函数
%在上述代码中，首先提取每个规则的结论MF的隶属度值和对应的规则强度。
%然后，使用calcOutputMF函数计算每个输出变量的隶属度值，并存储在一个单元格数组中。
    numOutputs = size(RuleParams, 2);
    outputMFValues = cell(1, numOutputs);
    
    for i = 1:numOutputs
        consequentMFValues = RuleParams(:,i).consequentMF;
        outputMFValues{i} = calcOutputMF(consequentMFValues, ruleStrengths);
    end
    
end
