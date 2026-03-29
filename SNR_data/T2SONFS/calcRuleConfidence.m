function RuleConfidence = calcRuleConfidence(RuleParams, inputs, T2MFParams)
%在上述代码中，首先提取规则的前提和结论参数。然后，计算前提MF的隶属度值，
%以及根据前提MF和结论参数计算规则的置信度和结论MF的隶属度值。
%最后，对结论MF进行归一化并更新规则参数，包括前提MF的隶属度值和结论MF的隶属度值。
    % extract rule antecedent and consequent parameters
    antecedentParams = RuleParams.antecedentParams;
    consequentParams = RuleParams.consequentParams;
    
    % calculate antecedent MF values
    antecedentMFValues = [];
    for i = 1:length(antecedentParams)
        antecedentMFType = antecedentParams(i).MFType;
        antecedentInput = inputs(i);
        antecedentMFParams = T2MFParams(i).params;
        antecedentMFValues = [antecedentMFValues; calcInputMF(antecedentMFType, [antecedentInput, antecedentMFParams])];
    end
    
    % calculate rule confidence
    if strcmp(RuleParams.connectiveType, 'and')
        RuleConfidence = min(antecedentMFValues);
    elseif strcmp(RuleParams.connectiveType, 'or')
        RuleConfidence = max(antecedentMFValues);
    end
    
    % calculate consequent MF values
    consequentMFType = consequentParams.MFType;
    consequentMFParams = T2MFParams(end).params;
    consequentMFValues = calcOutputMF(consequentMFType, antecedentMFValues, consequentMFParams);
    
    % normalize consequent MF values
    consequentMFValues = consequentMFValues./sum(consequentMFValues);
    
    % update rule parameters
    RuleParams.antecedentMFValues = antecedentMFValues;
    RuleParams.consequentMFValues = consequentMFValues;
end
