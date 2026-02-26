close all; clear;
clc;
addpath(genpath('../data'));
%addpath(genpath('/net/hico/data/users/hao/My_Experiments/2016_Semisupervised_clustering'));
addpath(genpath('DPMM_variational/vdpgm-bj'));
addpath(genpath('misc/'));
addpath(genpath('brain_criteria/'));
addpath(genpath('npy-matlab/'));
addpath(genpath('ACC_codes/'));
%%
rand('seed',0); randn('seed',0);
feature_path=fullfile('C:\Users\ee11b\Layer_Clustering\features\TBI\G3_mFPI_Vehicle\G3_BR#14_HC_11L');

centroids=readNPY(fullfile(feature_path,'NeuN_centroids_ver1.npy'));%_ver1.npy')';
features=readNPY(fullfile(feature_path,'NeuN_features_ver1.npy'));%_ver1.npy')';

output_folder_label='all_features_TBI';
output_folder=strcat('../whole_pipeline/S1_',output_folder_label);
if ~exist(output_folder, 'dir')
   mkdir(output_folder)
end
top_or_bottom=0;
if contains(output_folder,'top')
    %if top 
    %get top coordinates
    mask=imread(fullfile(feature_path,'cortex_top_ver1.tif'));
    top_or_bottom=1;
else
    if contains(output_folder,'bottom')
    %get bottom coordinates
        mask=imread(fullfile(feature_path,'cortex_bottom_ver1.tif'));
        top_or_bottom=1;
    else
       top_or_bottom=0;
    end
end
if top_or_bottom==1
    ids_mask=[];
    for i=1:size(centroids,1)
        if mask(centroids(i,2),centroids(i,1))>0
            ids_mask=[ids_mask;i];
        end
    end
    centroids_mask=centroids(ids_mask,:)';
    features_mask=features(ids_mask,:)';
    %features: c_x, c_y, area, orientation, eccentricity, dist_from_outline_outer,dist_from_outline_inner
    %eccentricity not very useful
else
    centroids_mask=centroids';
    features_mask=features';
end

%ids=[3,4,6,7,8];
%features_mask=features_mask(ids,:);
% centroids=readNPY('NeuN_centroids_ver1.npy')';
% features=readNPY('NeuN_features_ver1.npy')';

data_brain.centroids=centroids_mask;
data_brain.features=features_mask;

fraction_train = 0.4;

r = size(features,2); % 

 im=imread('S1_R2C4_8bit_6.png');
 im1(:,:,1)=imadjust(im);
 im1(:,:,2)=imadjust(im);
 im1(:,:,3)=imadjust(im);
 clear im;
 
 width=1500;
 height=1000;
 
% generate train and test data
data = randomsubsampling_brain(data_brain,fraction_train);

trainX = data.features1; 
testX = data.features2;
trainX_c = data.centroids1;
testX_c = data.centroids2;
trainX_ind = data.ind1;
testX_ind = data.ind2;

Xall = [trainX, testX];
call = [trainX_c, testX_c];
Xall_ind = [trainX_ind,testX_ind];
% must-link (between pixels)
%symmetry constraint
num_must_links=5;

%get must-link for criteria 1:everything close to each other and close cortical depth is a must-link
ML1=must_link1(num_must_links,trainX,trainX_c);

%get must-link for criteria 2:evertyhing symmertic and close cortical depth is a must-link
ML2=must_link2(num_must_links,trainX,trainX_c); %%

%ML1 and Ml2 
subplot(1,2,1);
display_ML(ML1,trainX_c);
title('Must-link constraint type 1');
subplot(1,2,2);
display_ML(ML2,trainX_c);
title('Must-link constraint type 2');

%get combined ML
ML=combine_ML(ML1,ML2);

% Z = cellfun(@(x)reshape(x,1,[],1),ML,'un',0);
% out = cell2mat(Z);
% 
% k=1;
% for i=1:length(out)
%     out_i=out(i,:);
%     y_ind_1=find(ismember(out,out_i(1)));
%     y_ind_2=find(ismember(out,out_i(2)));
%     if length(y_ind_1)>1 || length(y_ind_2)>1
%         y_ind_1, y_ind_2
%     end
%     ind=[unique(out(y_ind_1)),unique(out(y_ind_2))];%% MIGHT CAuse problems
%     ML_final{k,1}=ind;
%     k=k+1;
% end

trainSP_ind={};
CL=cell(length(ML),1);
% Normalization %think if needed for VPDMM
% [Xall_n, ~] = normalizationfcn(Xall,Xall,2);
% PCA
% m = mean(Xall_n,2);
% Xall_n = bsxfun(@minus,Xall_n,m);
%     [T, Xall_r] = pca(Xall_n,r);
% Xall_r = Xall;

% Variational Inference
% ML and CL constraints will be used in function mk_log_lambda()


Xall_n_centered = (Xall - repmat(mean(Xall,2),1,size(Xall,2)));

total_const=0;
max_const=200;
iter=1;

num_cluster_total=15;
plotColors = jet(num_cluster_total);

num_const=0;
num_const_man=0;

total_iter=10;

while iter<total_iter
    total_const=total_const+num_const+num_const_man;
    opts = mkopts_bjrnd(num_cluster_total);
    opts = mkopts_bj_MLCL(num_cluster_total, Xall_ind,trainSP_ind,ML,CL);
    opts.alpha = 10; % fixed during inference
    % opts.B0 = 0.05 * eye(size(Xall_r,1));
    %Xall_r_centered = (Xall_r - repmat(mean(Xall_r,2),1,size(Xall_r,2)));
    %opts.B0 = 1*diag(diag(Xall_r_centered * Xall_r_centered')) / size(Xall_r,2);
    
    opts.B0 = 1*diag(diag(Xall_n_centered * Xall_n_centered')) / size(Xall,2);
    opts.get_q_of_z = 1;
    start_time = clock;
    result = vdpgm_bj(Xall, opts);
    run_time = etime(clock, start_time);
    [~, cluster_labels] = max(result.q_of_z, [], 2);

    %% CLUSTER CLEANING
    %if low population for a cluster, discard it
    probs_clean=cluster_cleaning(result,50);
    [~, preds_clean] = max(probs_clean, [], 2);
    
    [ml_constrained,cl_constrained]=percent_constrained(preds_clean,ML,CL);
     
     ML_labeled(iter)=size(ML,1);
     CL_labeled(iter)=size(CL,1);
     ml_fullfiled_frac(iter)=ml_constrained;
     cl_fullfiled_frac(iter)=cl_constrained;
     
     num_cluster(iter) = length(unique(preds_clean));
     free_energy(iter) = result.free_energy;
    %     NMI(ii) = NormalizedMutualInfo(Yall, cluster_labels);
    %     RI(ii) = RandIndex(Yall, cluster_labels);
    % 
   
   
    unique_preds=unique(preds_clean);
    %
    clf;
    set(gcf,'position',[1,1,width,height])
    imshow(im1);
    hold on;
    for j=1:length(unique_preds)
        %j, unique_preds(j)
        call_j=call(:,preds_clean==unique_preds(j));
        plot(call_j(1,:),call_j(2,:),'o','Color',plotColors(unique_preds(j),:),'MarkerSize',1);
        %scatter(call_j(1,:),call_j(2,:),[],plotColors(unique_preds(j)));
        hold on;
    end   
    
    new_preds=zeros(size(preds_clean));
    if iter>1
        clf;
        subplot(1,2,1);
        set(gcf,'position',[1,1,width,height])
        imshow(im1);
        hold on;
        gscatter(call(1,:),call(2,:),prev_preds);
        title('Old clusters');
        subplot(1,2,2);
        set(gcf,'position',[1,1,width,height])
        imshow(im1);
        hold on;
        gscatter(call(1,:),call(2,:),preds_clean);
        title('New clusters');
        new_preds=zeros(size(preds_clean));
        
        lbls_done=[];
        %match cluster labels
        labels_to_match=input('Enter all label pairs (old, new) to be matched');
        %format: [[28,40],[27,8],[5,12],[10,15],[19,27],[6,3],[25,6],[37,13]]
        sz_x=2;
        sz_y=floor(length(labels_to_match)/2);
        labels_to_match=reshape(labels_to_match,[sz_x,sz_y]);
        for j=1:sz_y
            old_cl=labels_to_match(1,j);
            new_cl=labels_to_match(2,j);
            new_preds(preds_clean==new_cl)=old_cl;
        end
        lbls_left=setdiff(unique(preds_clean),labels_to_match(2,:));
        extra_lbls_avail=setdiff(1:num_cluster_total,unique(new_preds));
        for j=1:length(lbls_left)
            new_preds(preds_clean==lbls_left(j))=extra_lbls_avail(j);
        end
        preds_clean=new_preds;
        unique_preds=unique(preds_clean);
    end
    
    clf;
    set(gcf,'position',[1,1,width,height])
    imshow(im1);
    hold on;
    for j=1:length(unique_preds)
        %j, unique_preds(j)
        call_j=call(:,preds_clean==unique_preds(j));
        plot(call_j(1,:),call_j(2,:),'o','Color',plotColors(unique_preds(j),:),'MarkerSize',1);
        %scatter(call_j(1,:),call_j(2,:),[],plotColors(unique_preds(j)));
        hold on;
    end
%     unique_new_preds=unique(new_preds);
%      for j=1:length(unique_new_preds)
%         %j, unique_preds(j)
%         call_j=call(:,new_preds==unique_new_preds(j));
%         if unique_new_preds(j)>0
%             plot(call_j(1,:),call_j(2,:),'o','Color',plotColors(unique_new_preds(j),:));
%             %scatter(call_j(1,:),call_j(2,:),[],plotColors(unique_preds(j)));
%             hold on;
%         end
%     end
    prev_preds=preds_clean;
    %set(gca,'xdir','reverse','ydir','reverse');
    %colormap(jet);
    %colorbar;
    title([num2str(num_cluster(iter)),'Clusters found']);
    saveas(gcf,fullfile(output_folder,strcat('clusters_iter_',num2str(iter),'.png')));
    writeNPY(preds_clean,fullfile(output_folder,strcat('preds_iter_',num2str(iter),'.npy')));
    %
    %savefig(strcat('../whole_pipeline/S1_ver1/iter_',num2str(iter),'.fig'));
    %% GET HIGHEST BORDER SCORE POINTS from each CLUSTER
    selected_ids = get_all_border_scores(preds_clean,probs_clean,result,Xall,call,ML,CL,iter,output_folder);

    %% GET UNCERTAINTY SCORES FOR THE SELECTED IDS
    scores=get_uncertainty_scores(selected_ids,preds_clean,call',ML,CL,4);

    %% GET PAIRS TO BE LABELED 10
    [pairs_X,pairs_Y] = pairs_to_label(scores,preds_clean,Xall,ML,CL,selected_ids,10);

    %% GET LABELS AND UPDATE CONSTRAINTS
    [ML_new,CL_new,num_const] = get_labels(call,pairs_X,pairs_Y,im1);

    % all 1 and one -1 s give bugs in line 197
    %% UPDATE ML and CL
    if num_const>0
        [ML,CL]=update_constraints(ML,CL,ML_new,CL_new);
    end
    
%     %% GET MANUAL PAIRS TO LABEL
%     [ML_new,CL_new,num_const_man] = get_manual_labels(call,preds_clean,im1);
%     if num_const_man>0
%         [ML,CL]=update_constraints(ML,CL,ML_new,CL_new);
%     end
   
    iter=iter+1;
end
save(fullfile(output_folder,'imp_values.mat'),'num_cluster','ML_labeled','CL_labeled','ml_fullfiled_frac','cl_fullfiled_frac','free_energy');