function inputMFValues = evalInputMFs(inputs, T1MFParams)
%在上述代码中，首先提取输入变量的MF类型和参数。然后，对每个输入变量分别计算其隶属度值，并存储在一个单元格数组中。
    numInputs = length(inputs);
    inputMFValues = cell(1, numInputs);
    
    for i = 1:numInputs
        inputMFType = T1MFParams(i).MFType;
        inputMFParams = T1MFParams(i).params;
        inputMFValues{i} = calcInputMF(inputMFType, [inputs(i), inputMFParams]);
    end
    
end
