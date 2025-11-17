function outputValue = evalOutputDefuzzification(outputMFValues, outputRange)
%用于计算输出变量的去模糊化值：
    numOutputs = length(outputMFValues);
    outputValue = zeros(1, numOutputs);
    
    for i = 1:numOutputs
        outputValue(i) = defuzzify(outputMFValues{i}, outputRange{i});
    end
    
end
%在上述代码中，首先提取输出变量的隶属度值和范围。然后，使用defuzzify函数计算每个输出变量的去模糊化值，并存储在一个数组中。