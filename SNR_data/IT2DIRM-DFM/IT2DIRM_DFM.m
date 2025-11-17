function [Output,SYST] =IT2DIRM_DFM(Input,SYST,Mode)
warning('off')
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%         Configuration         %%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%% Configuration of the Dataset
%DatasetConfig_manually % Manually dataset definition


%% configuration file


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%            Method             %%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%% "learning"mode
if strcmp(Mode,'Learning')==1
if isempty(SYST)==1
%% Initialization - Algorithm 3 Steps 2-3
SYST=IT2wmdeepzb(Input.mm,Input.datain,Input.dataout);

%% Iterative Learning algorithm - iMU-ZOTS algorithm- Algorithm 3 Step 4

%% Final Train Results
Output.Ye= IT2wmdeepyy(Input.mm,SYST,Input.datain);
Output.Ye=Output.Ye;
end
end
%% "Testing"mode
if strcmp(Mode,'Testing')==1
    Output.Ye=IT2wmdeepyy(Input.mm,SYST,Input.datain);
    Output.Ye=Output.Ye;
end
end