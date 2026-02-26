addpath(genpath('npy-matlab/'));
OUTPUTdir='C:\Users\ee11b\Layer_Clustering\matlab_codes\matlab_codes\new_results\results_TBI_layer_new_v3';
FeaturePath='C:\Users\ee11b\Layer_Clustering\features\TBI_layer_specific\sham\features\';

hulls=fullfile(OUTPUTdir,'hulls');

% ids_foxp1=readNPY(fullfile(FeaturePath,'ids_foxp1_new.npy'));
% ids_necab1=readNPY(fullfile(FeaturePath,'ids_necab1_new.npy'));

centroids_foxp1=readNPY(fullfile(FeaturePath,'centroids_foxp1_new_clean.npy'));
centroids_necab1=readNPY(fullfile(FeaturePath,'centroids_necab1_new_clean.npy'));

hull_23=imread(fullfile(hulls,'hull_layer23_smooth.png'));
hull_4=imread(fullfile(hulls,'hull_layer4_smooth.png'));
hull_5=imread(fullfile(hulls,'hull_layer5_smooth.png'));
hull_6=imread(fullfile(hulls,'hull_layer6_smooth.png'));

Det_foxp1_23=0;
Det_foxp1_4=0;
Det_foxp1_5=0;
Det_foxp1_6=0;

for i=1:size(centroids_foxp1)
    if hull_6(round(centroids_foxp1(i,2)),round(centroids_foxp1(i,1)))>0
        Det_foxp1_6=Det_foxp1_6+1;
    else
        if hull_5(round(centroids_foxp1(i,2)),round(centroids_foxp1(i,1)))>0
            Det_foxp1_5=Det_foxp1_5+1;
        else 
            if hull_4(round(centroids_foxp1(i,2)),round(centroids_foxp1(i,1)))>0
                Det_foxp1_4=Det_foxp1_4+1;
            else
                if hull_23(round(centroids_foxp1(i,2)),round(centroids_foxp1(i,1)))>0
                    Det_foxp1_23=Det_foxp1_23+1;
                end
            end
        end
    end
end

Det_necab1_23=0;
Det_necab1_4=0;
Det_necab1_5=0;
Det_necab1_6=0;

for i=1:size(centroids_necab1)
    if hull_4(round(centroids_necab1(i,2)),round(centroids_necab1(i,1)))>0
        Det_necab1_4=Det_necab1_4+1;
    else
        if hull_5(round(centroids_necab1(i,2)),round(centroids_necab1(i,1)))>0
            Det_necab1_5=Det_necab1_5+1;
        else 
            if hull_6(round(centroids_necab1(i,2)),round(centroids_necab1(i,1)))>0
                Det_necab1_6=Det_necab1_6+1;
            else
                if hull_23(round(centroids_necab1(i,2)),round(centroids_necab1(i,1)))>0
                    Det_necab1_23=Det_necab1_23+1;
                end
            end
        end
    end
end

%Necab1 detected
Det_necab1_4/(Det_necab1_23+Det_necab1_4+Det_necab1_5+Det_necab1_6)

%FOXP1 detected
Det_foxp1_6/(Det_foxp1_23+Det_foxp1_4+Det_foxp1_5+Det_foxp1_6)