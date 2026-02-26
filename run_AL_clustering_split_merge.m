function [] = run_AL_clustering_split_merge(varargin)

    tic
    addpath(genpath('../data'));
    addpath(genpath('DPMM_variational/vdpgm-bj'));
    addpath(genpath('misc/'));
    addpath(genpath('brain_criteria/'));
    addpath(genpath('npy-matlab/'));
    addpath(genpath('ACC_codes/'));
    addpath(genpath('subplot_tight'));
    addpath(genpath('post-processing'));
    addpath(genpath('cbrewer/'));
    
    %% LOAD ALL INPUTS
    defaultFeaturePath='C:\Users\ee11b\Layer_Clustering\features\50_plex\S1\NeuN_features.npy';
    defaultCentroidPath='C:\Users\ee11b\Layer_Clustering\features\50_plex\S1\NeuN_centroids.npy';
    defaultOUTPUTdir='results_S1_new_v3_prasad';
    defaultHEALTHYbrain=0; %0 for injured brain
    defaultcompressedNeuNPath='C:\Users\ee11b\Layer_Clustering\features\50_plex\S1\new\NeuN_new.png';
    defaultREGION=1; %0 for whole, 1 for top, 2 for bottom
    defaultMASKdir='C:\Users\ee11b\Layer_Clustering\features\50_plex\S1\'; %top and bottom masks
    defaultCorticalID=3; %3 for S1
    defaultCLASSIFICATIONdir='C:\Users\ee11b\Layer_Clustering\features\50_plex\S1\new\';
    defaultFeaturePathall='C:\Users\ee11b\Layer_Clustering\features\50_plex\S1\NeuN_features_ver1.npy';
    defaultCentroidPathall='C:\Users\ee11b\Layer_Clustering\features\50_plex\S1\NeuN_centroids_ver1.npy';
    defaultClusterEvaluation=0;
    
    p=inputParser;

    addParameter(p,'Features_PATH',defaultFeaturePath,@ischar);
    addParameter(p,'Centroids_PATH',defaultCentroidPath,@ischar);
    addParameter(p,'Features_PATH_all',defaultFeaturePathall,@ischar);
    addParameter(p,'Centroids_PATH_all',defaultCentroidPathall,@ischar);
    addParameter(p,'OUTPUT_DIR',defaultOUTPUTdir,@ischar);
     addParameter(p,'HEALTHY',defaultHEALTHYbrain,@isnumeric);
    addParameter(p,'NeuN_PATH',defaultcompressedNeuNPath,@ischar);
    addParameter(p,'REGION',defaultREGION,@isnumeric);
    addParameter(p, 'MASK_DIR',defaultMASKdir, @ischar);
    addParameter(p, 'CORTICAL_ID',defaultCorticalID, @isnumeric);
    addParameter(p, 'CLASSIFICATION_DIR',defaultCLASSIFICATIONdir,@ischar);
    addParameter(p, 'CLUSTER_EVALUATION', defaultClusterEvaluation, @isnumeric);
    
    parse(p,varargin{:});
    
    if p.Results.CLUSTER_EVALUATION==1 && isempty(strfind(p.Results.Centroids_PATH,'S1'))
        disp('Cluster Evaulation not possible, continuing without cluster evaluation');
        p.Results.CLUSTER_EVALUATION=0;
    end
    
    if p.Results.CLUSTER_EVALUATION==1
        eval_mode=1;
    else
        eval_mode=0;
    end
    
    %% GET FEATURES AND CENTROIDS and cortical depth
    rand('seed',0);randn('seed',0);
    centroids=readNPY(p.Results.Centroids_PATH);
    features_raw=readNPY(p.Results.Features_PATH);
    cortical_id=p.Results.CORTICAL_ID; %for TBI
    
    ids=[1,3,4,5,7,8,9,10,11]; %circularity removed
    features=features_raw(:,ids);
    features(:,2)=deg2rad(features(:,2));
    features(:,5)=deg2rad(features(:,5));
%     
    %% LOAD DISPLAY IMAGE
    im=imread(p.Results.NeuN_PATH);
    im1(:,:,1)=imadjust(im);
    im1(:,:,2)=imadjust(im);
    im1(:,:,3)=imadjust(im);
    clear im;
    
    %% CREATE OUTPUT DIR
    output_folder=strcat('../new_results_v7/',p.Results.OUTPUT_DIR);
    if ~exist(output_folder, 'dir')
       mkdir(output_folder)
    end
    if ~exist(fullfile(output_folder,'iterations'), 'dir')
        mkdir(fullfile(output_folder,'iterations'))
    end
    %% REGION SELECTION
    [centroids,features]=region_of_operation(centroids,features,p.Results.REGION,p.Results.MASK_DIR);
    
    %% PARAMS
    
    pca_on=false;%true;
    r = 5;
    fraction_train = 0.4;
    %symmetry constraint
    num_must_links=5; %5
    
    data_brain.centroids=centroids;
    data_brain.features=features;
    
    %% generate train and test data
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
    
    writeNPY(call,fullfile(output_folder,'centroids_ordered.npy'));
    writeNPY(Xall,fullfile(output_folder,'features_ordered.npy'));
    writeNPY(Xall_ind,fullfile(output_folder,'ids_ordered.npy'));
    
    cortical_depth=Xall(cortical_id,:);
    %% INITAILIZE MUST-LINKS AND CANNOT_LINKS
 
    ML{1,1}=[];
   
    trainSP_ind={};
    CL=cell(length(ML),1);
    
    %% FEATURE NORMALIZATION
    if pca_on
        % PCA
        m = mean(Xall,2);
        Xall_n = bsxfun(@minus,Xall,m);
        [~, Xall_r] = pca(Xall_n,r);
    else
        Xall_r=Xall;
    end
    
    %% INITIALIZATIONS
    
    total_iter=100;
    ML_labeled=zeros(1,total_iter);
    CL_labeled=zeros(1,total_iter);
    ml_fullfiled_frac=zeros(1,total_iter);
    cl_fullfiled_frac=zeros(1,total_iter);
    free_energy=zeros(1,total_iter);
    num_cluster=zeros(1,total_iter);
    
    iter=1;
    num_cluster_total=40;
    plotColors = jet(num_cluster_total+40);
    plotColors = plotColors(21:end-20,:);
    
    %initial clustering
    init_const=size(ML,1);
    
    [result, preds_clean,probs_clean] = run_clustering(15,ML,CL,Xall_ind,trainSP_ind,call,Xall_r);
  
     prev_probs=probs_clean; %These will be used to get probability for keep ids
     prev_preds=preds_clean; %These will be used to get preds for keep ids
            
    [ml_constrained,cl_constrained]=percent_constrained(preds_clean,ML,CL);
    plotColors=plotColors(randperm(num_cluster_total),:);
    
    prev_preds=save_clustering_results(preds_clean,probs_clean, call,iter,plotColors,im1,output_folder);
    
     ML_labeled(iter)=size(ML,1);
     CL_labeled(iter)=size(CL,1);
     ml_fullfiled_frac(iter)=ml_constrained;
     cl_fullfiled_frac(iter)=cl_constrained;
     const_labeled(iter)=0;
     
     num_cluster(iter) = length(unique(preds_clean));
         
    total_const=init_const;
    
    keep_cluster_ids=cell(num_cluster_total,1);
    ids_remaining=1:size(call,2);
    classification_table=readtable(fullfile(p.Results.CLASSIFICATION_DIR,'classification_table.csv'));
    
    %cluster_scores=cluster_evaluation_v4(cortical_depth,probs_clean, preds_clean,call,plotColors,im1,output_folder,iter,eval_mode);
    
    %scores_prev=0;
    cluster_scores_all=[];
    
    layers_1=[];
    layers_23=[];
    layers_4=[];
    layers_5=[];
    layers_6a=[];
    layers_6b=[];
    
    %scores_new=sum(cluster_scores);
    keep_clustering='y';
    keep_clusters_all=[];
    
    while iter<=total_iter && (keep_clustering~='Y' || keep_clustering~='y')
%          scores_prev=scores_new;
%         
         tic
         show_clusters(call,preds_clean,plotColors,im1);
         keep_clustering=input('Continue clustering ? (Y/N)','s');
         iter_label=0;

         if keep_clustering=='Y' || keep_clustering=='y'
            
            [split_clusters, keep_clusters]=clusters_based_actions(preds_clean,call,plotColors,im1,output_folder,keep_cluster_ids,classification_table);
            %receive new constarints
            keep_clusters_all=horzcat(keep_clusters_all,keep_clusters);
            if ~isempty(keep_clusters)
                preds_clean_new=zeros(size(call,2),1);
                probs_clean_new=zeros(size(call,2),size(keep_clusters_all,2));
                        
                for j=1:size(keep_clusters_all,2)
                     preds_clean_new(preds_clean==keep_clusters_all(j))=j;
                     probs_clean_new(preds_clean==keep_clusters_all(j),:)=probs_clean(preds_clean==keep_clusters_all(j),keep_clusters_all);
                end
                probs_clean_new=probs_clean_new./sum(probs_clean_new,2);
                probs_clean_new(isnan(probs_clean_new))=1/length(keep_clusters_all);
                % need to keep probabilities for all
                
                keep_clusters_all=unique(preds_clean_new)';
                keep_clusters_all=keep_clusters_all(keep_clusters_all>0);
                
                for j=1:size(keep_clusters_all,2)
                    if isempty(keep_cluster_ids{keep_clusters_all(j)})
                        % not already there, then store
                        keep_cluster_ids{j}=find(preds_clean_new==j);
                        ids_remaining=setdiff(ids_remaining,find(preds_clean_new==j));
                        %lose the other from preds and probs
                        
                    end
                end
                
                nmi_values(iter)=nmi(prev_preds,preds_clean_new);
                prev_preds=preds_clean_new;
                prev_probs=probs_clean_new;
                
                %this cluster needs to be kept, remove it from the data being
                %processed or change it's label manually 
                %store the id groups which neejd to be kept together
            end
            %% HANDLING CLUSTERS TO BE SPLIT
            if ~isempty(split_clusters)
                %% GET random  POINTS from each CLUSTER to be split
                split_selected_ids = get_cluster_prob_scores(preds_clean,result,call,iter,output_folder,split_clusters,'split',plotColors);
                %% GET UNCERTAINTY SCORES FOR THE SELECTED IDS
                [scores_high, ids_high]=get_uncertainty_selected_scores(im1,split_selected_ids,preds_clean,call',iter,ML,CL,5,output_folder,plotColors);
                %merge_selected_ids = 
                %top 100 scores
                %% GET PAIRS TO BE LABELED, these pairs each belong to same cluster pair
                %pairs_X = pairs_to_split(scores_high,preds_clean,Xall_r,ML,CL,ids_high,10);
                %pairs_X = pairs_to_split(scores,preds_clean,Xall_r,ML,CL,split_selected_ids,10);
                [pairs_X,pairs_Y]=pairs_to_label(scores_high,preds_clean,call,Xall_r,ML,CL,ids_high,10);
                %% show pairs_X and pairs_Y
                if ~isempty(pairs_X)
                    imshow(im1);
                    colors=['r*-';'g*-';'c*-';'y*-';'m*-'];
                    for i=1:5
                        hold on
                        x1=call(1,pairs_X(i,1));
                        x2=call(1,pairs_X(i,2));
                        y1=call(2,pairs_X(i,1));
                        y2=call(2,pairs_X(i,2));
                        plot([x1, x2], [y1, y2],colors(i),'LineWidth',1.5);
                    end
                    saveas(gcf,fullfile(output_folder,'iterations',strcat('pairs_X_iter_',num2str(iter),'.png')));
                    %% GET LABELS AND UPDATE CONSTRAINTS
                    [ML_new_auto,CL_new_auto,num_const_split] = get_labels(call,pairs_X,[],im1,output_folder,'splitA',iter);
                    %% UPDATE ML and CLzxxsz xc s
                    iter_label=iter_label+num_const_split;
                    if num_const_split>0
                        [ML,CL]=update_constraints(ML,CL,ML_new_auto,CL_new_auto);
                    end
                end
                if ~isempty(pairs_Y)
                    clf;
                    imshow(im1);
                    colors=['r*-';'g*-';'c*-';'y*-';'m*-'];
                    for i=1:5
                        hold on
                        x1=call(1,pairs_Y(i,1));
                        x2=call(1,pairs_Y(i,2));
                        y1=call(2,pairs_Y(i,1));
                        y2=call(2,pairs_Y(i,2));
                        plot([x1, x2], [y1, y2],colors(i),'LineWidth',5);
                    end
                    saveas(gcf,fullfile(output_folder,'iterations',strcat('pairs_Y_iter_',num2str(iter),'.png')));

                    [ML_new_auto,CL_new_auto,num_const_split] = get_labels(call,pairs_Y,[],im1,output_folder,'splitB',iter);
                    %% UPDATE ML and CLzxxsz xc s
                    iter_label=iter_label+num_const_split;
                    if num_const_split>0

                        [ML,CL]=update_constraints(ML,CL,ML_new_auto,CL_new_auto);
                    end
                end
            end
            
            [layers_1,layers_23,layers_4,layers_5,layers_6a,layers_6b,cluster_scores]=cluster_evaluation_v4(cortical_depth,prev_probs, prev_preds, call,plotColors,im1,output_folder,iter,eval_mode ,layers_1,layers_23,layers_4,layers_5,layers_6a,layers_6b);
            cluster_scores_all=[cluster_scores_all;cluster_scores];
             %update layers 23
                
            close all;
            %% NEW CLUSTERING
            [result, preds_remaining,probs_remaining] = run_clustering_new(ids_remaining,15,ML,CL,Xall_ind,trainSP_ind,call,Xall_r);
    
            unique_preds_old=unique(prev_preds);
            unique_preds_new=unique(preds_remaining);
            
            num_cluster_total=length(unique_preds_new) + length(unique_preds_old);
            
            preds_clean=zeros(size(call,2),1);
            if find(unique_preds_old==0)
                way=1;
                probs_clean=zeros(size(call,2),num_cluster_total-1); %aim is to get rid of 0
            else
                way=0;
                probs_clean=zeros(size(call,2),num_cluster_total);
            end  
            
            %first copy the original
            if way==1
                for j=1:size(unique_preds_old,1)
                     if unique_preds_old(j)~=0
                        preds_clean(prev_preds==unique_preds_old(j),:)=j-1;%unique_preds_old(j);
                        probs_clean(prev_preds==unique_preds_old(j),1:size(unique_preds_old,1)-1)=prev_probs(prev_preds==unique_preds_old(j),1:size(unique_preds_old,1)-1);
                     end
                end
            else
                for j=1:size(unique_preds_old,1)
                    preds_clean(prev_preds==unique_preds_old(j),:)=j;%unique_preds_old(j);
                    probs_clean(prev_preds==unique_preds_old(j),1:size(unique_preds_old,1))=prev_probs(prev_preds==unique_preds_old(j),1:size(unique_preds_old,1));
                end
             end
            
            %copying the new clustering
            %these will be renumbered
            for j=1:size(unique_preds_new,1)
                %% NOT SURE OF THIS
                if way==1
                    new_lbl=j+size(unique_preds_old,1)-1;
                    preds_clean(ids_remaining(preds_remaining==unique_preds_new(j)),:)=new_lbl;
                    probs_clean(ids_remaining(preds_remaining==unique_preds_new(j)),size(unique_preds_old,1):end)=probs_remaining(preds_remaining==unique_preds_new(j),unique_preds_new);     
                else
                    new_lbl=j+size(unique_preds_old,1);
                    preds_clean(ids_remaining(preds_remaining==unique_preds_new(j)),:)=new_lbl;
                    probs_clean(ids_remaining(preds_remaining==unique_preds_new(j)),size(unique_preds_old,1)+1:end)=probs_remaining(preds_remaining==unique_preds_new(j),unique_preds_new,1);
                end
            end
            
            %keep_clusters=union(keep_clusters,unique(preds_clean));
            % if there is a class 0 remove it
            
            
            probs_clean=probs_clean./sum(probs_clean,2);
            probs_clean(isnan(probs_clean))=1/(num_cluster_total-1);
            % need to keep probabilities for all
         
            [ml_constrained,cl_constrained]=percent_constrained(preds_clean,ML,CL);

            [prev_preds,prev_probs]=save_clustering_results(preds_clean,probs_clean, call,iter,plotColors,im1,output_folder);
            
            ML_labeled(iter)=size(ML,1);
            CL_labeled(iter)=size(CL,1);
            ml_fullfiled_frac(iter)=ml_constrained;
            cl_fullfiled_frac(iter)=cl_constrained;
            const_labeled(iter)=iter_label;
            
            num_cluster(iter) = length(unique(preds_clean));
            free_energy(iter) = result.free_energy;

            total_const=total_const+size(ML,1);
            
            %cluster_scores=cluster_evaluation_v4(cortical_depth,probs_clean,preds_clean,call,plotColors,im1,output_folder,iter,eval_mode);
            
            %scores_new=sum(cluster_scores);
            
            iter=iter+1;
            time_elapsed=toc;
   
             disp(strcat('Iteration time in : ',num2str(time_elapsed),' seconds'));
    
         else
             break
         end   
    end
    time_elapsed=toc;
    disp(strcat('CLUSTERING DONE in : ',num2str(time_elapsed),' seconds'));
    save(fullfile(output_folder,'imp_values.mat'),'nmi_values','num_cluster','ML_labeled','CL_labeled','ml_fullfiled_frac','cl_fullfiled_frac','free_energy','const_labeled','cluster_scores_all');
%     preds_clean=readNPY(fullfile(output_folder,'iterations',strcat('preds_iter_',num2str(iter-1),'.npy')));
%     probs_clean=readNPY(fullfile(output_folder,'iterations',strcat('probs_iter_',num2str(iter-1),'.npy')));
%     
    [layer_1,layer_23,layer_4,layer_5,layer_6]=post_processing_layers(cortical_depth,call,preds_clean,probs_clean,plotColors,im1,output_folder,classification_table);
    save_hulls(call,preds_clean,fullfile(output_folder,'hulls'),im1,layer_1,layer_23,layer_4,layer_5,layer_6)
    if ~isempty(layer_23)
        layer_heterogenity(im1,layer_23,call,preds_clean,Xall','layer2+3',output_folder);%features_raw(Xall_ind,:)); 
    end
    if ~isempty(layer_4)
        layer_heterogenity(im1,layer_4,call,preds_clean,Xall','layer4',output_folder);%features_raw(Xall_ind,:));
    end
    if ~isempty(layer_5)
        layer_heterogenity(im1, layer_5,call,preds_clean,Xall','layer5',output_folder);
    end
    if ~isempty(layer_6)
        layer_heterogenity(im1,layer_6,call,preds_clean,Xall','layer6',output_folder);
    end
    %              sublayer_save_hulls(call,preds_clean,fullfile(output_folder,'hulls'),im1,layer_1,layer_23,layer_4,layer_5,layer_6)
    %              sublayer_profile_cells(classification_table, output_folder, preds_clean, call, layer_1,layer_23,layer_4,layer_5,layer_6,p.Results.HEALTHY);
    %              sublayer_profile_neurons(p.Results.CLASSIFICATION_DIR,output_folder, preds_clean, call, layer_1,layer_23,layer_4,layer_5,layer_6);
    %              profile_cells(call, classification_table, output_folder,p.Results.HEALTHY);
    %              profile_neurons(p.Results.CLASSIFICATION_DIR,output_folder);
    %              %profile_neurons
    %writeNPY(rect_pos,fullfile(output_folder,'rect_coords.npy'));
    centroids_full=readNPY(p.Results.Centroids_PATH_all);
    features_full=readNPY(p.Results.Features_PATH_all);
    
    im_mask=imread(fullfile(p.Results.MASK_DIR,'cortex_top_ver1.png'));
    
    layer_neighborhood_interpolation(preds_clean,layer_1,layer_23,layer_4,layer_5,layer_6,im1,im_mask,call,centroids_full,features_full,cortical_depth,output_folder)
    
    layer_neighborhood_interpolation_v2(preds_clean,layer_1,layer_23,layer_4,layer_5,layer_6,im1,im_mask,call,centroids_full,features_full,cortical_depth,output_folder)

    time_elapsed=toc;
    close all;
    disp(strcat('LAYERS CREATION AND PROFILING DONE in : ',num2str(time_elapsed),' seconds'));
    
%     ids=1:4;
%     plot(cluster_scores_all(ids,1),'ro-')
%     hold on
%     plot(cluster_scores_all(ids,2),'go-')
%     hold on
%     plot(cluster_scores_all(ids,3),'mo-')
%     hold on
%     plot(cluster_scores_all(ids,4),'bo-')
%     legend('Layer 2+3','Layer 4','Layer 5','Layer 6');
%     xlabel('Layer Scores');
%     ylabel('Iterations');
%     ylim([0,1.1])
    

end