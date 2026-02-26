function sublayer_profile_neurons(classification_dir,output_folder, preds_clean, call, layer_1,layer_23,layer_4,layer_5,layer_6)
  tic
  if ~exist(fullfile(output_folder,'profiling'), 'dir')
       mkdir(fullfile(output_folder,'profiling'))
  end
  neurons_morphological_centroids=readNPY(fullfile(classification_dir,'NeuN_centroids_new.npy'));
  neurons_morphological_features=readNPY(fullfile(classification_dir,'NeuN_features_new.npy'));
  %% nu feat order:nucleus_area,nucleus_convex_area nucleus_eccentricity,nucleus_orientation, 
  % nucleus_ major axis length,dist_outer, dist_inner, density
  %% other feat order:rder:nucleus_area,nucleus_convex_area nucleus_eccentricity,nucleus_orientation,
  % nucleus_ major axis length,soma_area, soma_convex_area,soma_eccentricity, some_orientation,
  % soma major axis length, cell_area, cell_convex_area,cell_eccentricity, cell_orientation, 
  % cell _major axis length, dist_outer, dist_inner, density
  xc=neurons_morphological_centroids(:,1);
  yc=neurons_morphological_centroids(:,2);
  
  
  %% LAYER 1
  
  if ~isempty(layer_1)
      nucleus_area=[];
      nucleus_area_err=[];
      nucleus_len=[];
      nucleus_len_err=[];
      nucleus_ori=[];
      nucleus_ori_err=[];
      
      soma_area=[];
      soma_area_err=[];
      soma_len=[];
      soma_len_err=[];
      soma_ori=[];
      soma_ori_err=[];
      cluster_names={};
      for i=1:length(layer_1)
         mask=imread(fullfile(output_folder,'hulls',strcat('hull_cluster_',num2str(layer_1(i)),'.png')));
         ids=[];
         for j=1:size(xc,1)
            if mask(yc(j),xc(j))>0
                ids=[ids;j];
            end
         end
        sqrt_len_=sqrt(length(ids)); 
        feature_idx=1;
        nucleus_area=[nucleus_area;mean(neurons_morphological_features(ids,feature_idx))];
        nucleus_area_err=[nucleus_area_err;std(neurons_morphological_features(ids,feature_idx))/sqrt_len_];
        %nucleus lengths
        feature_idx=5;
        nucleus_len=[nucleus_len;mean(neurons_morphological_features(ids,feature_idx))];
        nucleus_len_err=[nucleus_len_err;std(neurons_morphological_features(ids,feature_idx))/sqrt_len_];
        %nucleus orientations
        feature_idx=4;
        nucleus_ori=[nucleus_ori;mean(neurons_morphological_features(ids,feature_idx))];
        nucleus_ori_err=[nucleus_ori_err;std(neurons_morphological_features(ids,feature_idx))/sqrt_len_];
        %soma areas
        feature_idx=6;
        soma_area=[soma_area;mean(neurons_morphological_features(ids,feature_idx))];
        soma_area_err=[soma_area_err;std(neurons_morphological_features(ids,feature_idx))/sqrt_len_];
        %soma lengths
        feature_idx=10;
        soma_len=[soma_len;mean(neurons_morphological_features(ids,feature_idx))];
        soma_len_err=[soma_len_err;std(neurons_morphological_features(ids,feature_idx))/sqrt_len_];
        %soma orientations
        feature_idx=9;
        soma_ori=[soma_ori;mean(neurons_morphological_features(ids,feature_idx))];
        soma_ori_err=[soma_ori_err;std(neurons_morphological_features(ids,feature_idx))/sqrt_len_];
        cluster_names{i}=strcat('Cluster Number ',num2str(layer_1(i)));
      end
  cluster_names= categorical(cluster_names);
  clf;
  plot1=subplot(2,3,1);
  bar(cluster_names,nucleus_area);
  hold on
  er=errorbar(cluster_names,nucleus_area,nucleus_area_err,nucleus_area_err);
  er.Color = [0 0 0];                            
  er.LineStyle = 'none'; 
  title('Nucleus Area');
  ylim(plot1,[0 1300]);
  
  plot2=subplot(2,3,2);
  bar(cluster_names,nucleus_len);
  hold on
  er=errorbar(cluster_names,nucleus_len,nucleus_len_err,nucleus_len_err);
  er.Color = [0 0 0];                            
  er.LineStyle = 'none'; 
  title('Nucleus Diameter');
  ylim(plot2,[0 100]);
  
  plot3=subplot(2,3,3);
  bar(cluster_names,nucleus_ori);
  hold on
  er=errorbar(cluster_names,nucleus_ori,nucleus_ori_err,nucleus_ori_err);
  er.Color = [0 0 0];                            
  er.LineStyle = 'none'; 
  title('Nucleus Orientation');
  ylim(plot3,[0 4]);
  
  plot4=subplot(2,3,4);
  bar(cluster_names,soma_area);
  hold on
  er=errorbar(cluster_names,soma_area,soma_area_err,soma_area_err);
  er.Color = [0 0 0];                            
  er.LineStyle = 'none'; 
  title('Soma Area');
  ylim(plot4,[0 1300]);
  
  plot5=subplot(2,3,5);
  bar(cluster_names,soma_len);
  hold on
  er=errorbar(cluster_names,soma_len,soma_len_err,soma_len_err);
  er.Color = [0 0 0];                            
  er.LineStyle = 'none'; 
  title('Soma Diameter');
  ylim(plot5,[0 100]);
  
  plot6=subplot(2,3,6);
  bar(cluster_names,soma_ori);
  hold on
  er=errorbar(cluster_names,soma_ori,soma_ori_err,soma_ori_err);
  er.Color = [0 0 0];                            
  er.LineStyle = 'none'; 
  title('Soma Orientation');
  ylim(plot6,[0 4]);
  
  saveas(gcf,fullfile(output_folder,'profiling','layer_1_cluster_neuron_profiling.png'));
  end

 %% LAYER 2+3
  
  if ~isempty(layer_23)
      nucleus_area=[];
      nucleus_area_err=[];
      nucleus_len=[];
      nucleus_len_err=[];
      nucleus_ori=[];
      nucleus_ori_err=[];
      
      soma_area=[];
      soma_area_err=[];
      soma_len=[];
      soma_len_err=[];
      soma_ori=[];
      soma_ori_err=[];
      
      cluster_names={};
      for i=1:length(layer_23)
         mask=imread(fullfile(output_folder,'hulls',strcat('hull_cluster_',num2str(layer_23(i)),'.png')));
         ids=[];
         for j=1:size(xc,1)
            if mask(yc(j),xc(j))>0
                ids=[ids;j];
            end
         end
        sqrt_len_=sqrt(length(ids)); 
        feature_idx=1;
        nucleus_area=[nucleus_area;mean(neurons_morphological_features(ids,feature_idx))];
        nucleus_area_err=[nucleus_area_err;std(neurons_morphological_features(ids,feature_idx))/sqrt_len_];
        %nucleus lengths
        feature_idx=5;
        nucleus_len=[nucleus_len;mean(neurons_morphological_features(ids,feature_idx))];
        nucleus_len_err=[nucleus_len_err;std(neurons_morphological_features(ids,feature_idx))/sqrt_len_];
        %nucleus orientations
        feature_idx=4;
        nucleus_ori=[nucleus_ori;mean(neurons_morphological_features(ids,feature_idx))];
        nucleus_ori_err=[nucleus_ori_err;std(neurons_morphological_features(ids,feature_idx))/sqrt_len_];
        %soma areas
        feature_idx=6;
        soma_area=[soma_area;mean(neurons_morphological_features(ids,feature_idx))];
        soma_area_err=[soma_area_err;std(neurons_morphological_features(ids,feature_idx))/sqrt_len_];
        %soma lengths
        feature_idx=10;
        soma_len=[soma_len;mean(neurons_morphological_features(ids,feature_idx))];
        soma_len_err=[soma_len_err;std(neurons_morphological_features(ids,feature_idx))/sqrt_len_];
        %soma orientations
        feature_idx=9;
        soma_ori=[soma_ori;mean(neurons_morphological_features(ids,feature_idx))];
        soma_ori_err=[soma_ori_err;std(neurons_morphological_features(ids,feature_idx))/sqrt_len_];
        cluster_names{i}=strcat('Cluster Number ',num2str(layer_23(i)));
      end
  cluster_names= categorical(cluster_names);
  clf;
  plot1=subplot(2,3,1);
  bar(cluster_names,nucleus_area);
  hold on
  er=errorbar(cluster_names,nucleus_area,nucleus_area_err,nucleus_area_err);
  er.Color = [0 0 0];                            
  er.LineStyle = 'none'; 
  title('Nucleus Area');
  ylim(plot1,[0 1300]);
  
  plot2=subplot(2,3,2);
  bar(cluster_names,nucleus_len);
  hold on
  er=errorbar(cluster_names,nucleus_len,nucleus_len_err,nucleus_len_err);
  er.Color = [0 0 0];                            
  er.LineStyle = 'none'; 
  title('Nucleus Diameter');
  ylim(plot2,[0 100]);
  
  plot3=subplot(2,3,3);
  bar(cluster_names,nucleus_ori);
  hold on
  er=errorbar(cluster_names,nucleus_ori,nucleus_ori_err,nucleus_ori_err);
  er.Color = [0 0 0];                            
  er.LineStyle = 'none'; 
  title('Nucleus Orientation');
  ylim(plot3,[0 4]);
  
  plot4=subplot(2,3,4);
  bar(cluster_names,soma_area);
  hold on
  er=errorbar(cluster_names,soma_area,soma_area_err,soma_area_err);
  er.Color = [0 0 0];                            
  er.LineStyle = 'none'; 
  title('Soma Area');
  ylim(plot4,[0 1300]);
  
  plot5=subplot(2,3,5);
  bar(cluster_names,soma_len);
  hold on
  er=errorbar(cluster_names,soma_len,soma_len_err,soma_len_err);
  er.Color = [0 0 0];                            
  er.LineStyle = 'none'; 
  title('Soma Diameter');
  ylim(plot5,[0 100]);
  
  plot6=subplot(2,3,6);
  bar(cluster_names,soma_ori);
  hold on
  er=errorbar(cluster_names,soma_ori,soma_ori_err,soma_ori_err);
  er.Color = [0 0 0];                            
  er.LineStyle = 'none'; 
  title('Soma Orientation');
  ylim(plot6,[0 4]);
  
  saveas(gcf,fullfile(output_folder,'profiling','layer_23_cluster_neuron_profiling.png'));
  end

  %% LAYER 4
  
  if ~isempty(layer_4)
      nucleus_area=[];
      nucleus_area_err=[];
      nucleus_len=[];
      nucleus_len_err=[];
      nucleus_ori=[];
      nucleus_ori_err=[];
      
      soma_area=[];
      soma_area_err=[];
      soma_len=[];
      soma_len_err=[];
      soma_ori=[];
      soma_ori_err=[];
      
      cluster_names={};
      for i=1:length(layer_4)
         mask=imread(fullfile(output_folder,'hulls',strcat('hull_cluster_',num2str(layer_4(i)),'.png')));
         ids=[];
         for j=1:size(xc,1)
            if mask(yc(j),xc(j))>0
                ids=[ids;j];
            end
         end
        sqrt_len_=sqrt(length(ids)); 
        feature_idx=1;
        nucleus_area=[nucleus_area;mean(neurons_morphological_features(ids,feature_idx))];
        nucleus_area_err=[nucleus_area_err;std(neurons_morphological_features(ids,feature_idx))/sqrt_len_];
        %nucleus lengths
        feature_idx=5;
        nucleus_len=[nucleus_len;mean(neurons_morphological_features(ids,feature_idx))];
        nucleus_len_err=[nucleus_len_err;std(neurons_morphological_features(ids,feature_idx))/sqrt_len_];
        %nucleus orientations
        feature_idx=4;
        nucleus_ori=[nucleus_ori;mean(neurons_morphological_features(ids,feature_idx))];
        nucleus_ori_err=[nucleus_ori_err;std(neurons_morphological_features(ids,feature_idx))/sqrt_len_];
        %soma areas
        feature_idx=6;
        soma_area=[soma_area;mean(neurons_morphological_features(ids,feature_idx))];
        soma_area_err=[soma_area_err;std(neurons_morphological_features(ids,feature_idx))/sqrt_len_];
        %soma lengths
        feature_idx=10;
        soma_len=[soma_len;mean(neurons_morphological_features(ids,feature_idx))];
        soma_len_err=[soma_len_err;std(neurons_morphological_features(ids,feature_idx))/sqrt_len_];
        %soma orientations
        feature_idx=9;
        soma_ori=[soma_ori;mean(neurons_morphological_features(ids,feature_idx))];
        soma_ori_err=[soma_ori_err;std(neurons_morphological_features(ids,feature_idx))/sqrt_len_];
        cluster_names{i}=strcat('Cluster Number ',num2str(layer_4(i)));
      end
  cluster_names= categorical(cluster_names);
  clf;
  plot1=subplot(2,3,1);
  bar(cluster_names,nucleus_area);
  hold on
  er=errorbar(cluster_names,nucleus_area,nucleus_area_err,nucleus_area_err);
  er.Color = [0 0 0];                            
  er.LineStyle = 'none'; 
  title('Nucleus Area');
  ylim(plot1,[0 1300]);
  
  plot2=subplot(2,3,2);
  bar(cluster_names,nucleus_len);
  hold on
  er=errorbar(cluster_names,nucleus_len,nucleus_len_err,nucleus_len_err);
  er.Color = [0 0 0];                            
  er.LineStyle = 'none'; 
  title('Nucleus Diameter');
  ylim(plot2,[0 100]);
  
  plot3=subplot(2,3,3);
  bar(cluster_names,nucleus_ori);
  hold on
  er=errorbar(cluster_names,nucleus_ori,nucleus_ori_err,nucleus_ori_err);
  er.Color = [0 0 0];                            
  er.LineStyle = 'none'; 
  title('Nucleus Orientation');
  ylim(plot3,[0 4]);
  
  plot4=subplot(2,3,4);
  bar(cluster_names,soma_area);
  hold on
  er=errorbar(cluster_names,soma_area,soma_area_err,soma_area_err);
  er.Color = [0 0 0];                            
  er.LineStyle = 'none'; 
  title('Soma Area');
  ylim(plot4,[0 1300]);
  
  plot5=subplot(2,3,5);
  bar(cluster_names,soma_len);
  hold on
  er=errorbar(cluster_names,soma_len,soma_len_err,soma_len_err);
  er.Color = [0 0 0];                            
  er.LineStyle = 'none'; 
  title('Soma Diameter');
  ylim(plot5,[0 100]);
  
  plot6=subplot(2,3,6);
  bar(cluster_names,soma_ori);
  hold on
  er=errorbar(cluster_names,soma_ori,soma_ori_err,soma_ori_err);
  er.Color = [0 0 0];                            
  er.LineStyle = 'none'; 
  title('Soma Orientation');
  ylim(plot6,[0 4]);
  
  saveas(gcf,fullfile(output_folder,'profiling','layer_4_cluster_neuron_profiling.png'));
  end

  %% LAYER 5
  
  if ~isempty(layer_5)
      nucleus_area=[];
      nucleus_area_err=[];
      nucleus_len=[];
      nucleus_len_err=[];
      nucleus_ori=[];
      nucleus_ori_err=[];
      
      soma_area=[];
      soma_area_err=[];
      soma_len=[];
      soma_len_err=[];
      soma_ori=[];
      soma_ori_err=[];
      
      cluster_names={};
      for i=1:length(layer_5)
         mask=imread(fullfile(output_folder,'hulls',strcat('hull_cluster_',num2str(layer_5(i)),'.png')));
         ids=[];
         for j=1:size(xc,1)
            if mask(yc(j),xc(j))>0
                ids=[ids;j];
            end
         end
        sqrt_len_=sqrt(length(ids)); 
        feature_idx=1;
        nucleus_area=[nucleus_area;mean(neurons_morphological_features(ids,feature_idx))];
        nucleus_area_err=[nucleus_area_err;std(neurons_morphological_features(ids,feature_idx))/sqrt_len_];
        %nucleus lengths
        feature_idx=5;
        nucleus_len=[nucleus_len;mean(neurons_morphological_features(ids,feature_idx))];
        nucleus_len_err=[nucleus_len_err;std(neurons_morphological_features(ids,feature_idx))/sqrt_len_];
        %nucleus orientations
        feature_idx=4;
        nucleus_ori=[nucleus_ori;mean(neurons_morphological_features(ids,feature_idx))];
        nucleus_ori_err=[nucleus_ori_err;std(neurons_morphological_features(ids,feature_idx))/sqrt_len_];
        %soma areas
        feature_idx=6;
        soma_area=[soma_area;mean(neurons_morphological_features(ids,feature_idx))];
        soma_area_err=[soma_area_err;std(neurons_morphological_features(ids,feature_idx))/sqrt_len_];
        %soma lengths
        feature_idx=10;
        soma_len=[soma_len;mean(neurons_morphological_features(ids,feature_idx))];
        soma_len_err=[soma_len_err;std(neurons_morphological_features(ids,feature_idx))/sqrt_len_];
        %soma orientations
        feature_idx=9;
        soma_ori=[soma_ori;mean(neurons_morphological_features(ids,feature_idx))];
        soma_ori_err=[soma_ori_err;std(neurons_morphological_features(ids,feature_idx))/sqrt_len_];
        cluster_names{i}=strcat('Cluster Number ',num2str(layer_5(i)));
      end
  cluster_names= categorical(cluster_names);
  clf;
  plot1=subplot(2,3,1);
  bar(cluster_names,nucleus_area);
  hold on
  er=errorbar(cluster_names,nucleus_area,nucleus_area_err,nucleus_area_err);
  er.Color = [0 0 0];                            
  er.LineStyle = 'none'; 
  title('Nucleus Area');
  ylim(plot1,[0 1300]);
  
  plot2=subplot(2,3,2);
  bar(cluster_names,nucleus_len);
  hold on
  er=errorbar(cluster_names,nucleus_len,nucleus_len_err,nucleus_len_err);
  er.Color = [0 0 0];                            
  er.LineStyle = 'none'; 
  title('Nucleus Diameter');
  ylim(plot2,[0 100]);
  
  plot3=subplot(2,3,3);
  bar(cluster_names,nucleus_ori);
  hold on
  er=errorbar(cluster_names,nucleus_ori,nucleus_ori_err,nucleus_ori_err);
  er.Color = [0 0 0];                            
  er.LineStyle = 'none'; 
  title('Nucleus Orientation');
  ylim(plot3,[0 4]);
  
  plot4=subplot(2,3,4);
  bar(cluster_names,soma_area);
  hold on
  er=errorbar(cluster_names,soma_area,soma_area_err,soma_area_err);
  er.Color = [0 0 0];                            
  er.LineStyle = 'none'; 
  title('Soma Area');
  ylim(plot4,[0 1300]);
  
  plot5=subplot(2,3,5);
  bar(cluster_names,soma_len);
  hold on
  er=errorbar(cluster_names,soma_len,soma_len_err,soma_len_err);
  er.Color = [0 0 0];                            
  er.LineStyle = 'none'; 
  title('Soma Diameter');
  ylim(plot5,[0 100]);
  
  plot6=subplot(2,3,6);
  bar(cluster_names,soma_ori);
  hold on
  er=errorbar(cluster_names,soma_ori,soma_ori_err,soma_ori_err);
  er.Color = [0 0 0];                            
  er.LineStyle = 'none'; 
  title('Soma Orientation');
  ylim(plot6,[0 4]);
  
  saveas(gcf,fullfile(output_folder,'profiling','layer_5_cluster_neuron_profiling.png'));
  end

  %% LAYER 6
  
  if ~isempty(layer_6)
      nucleus_area=[];
      nucleus_area_err=[];
      nucleus_len=[];
      nucleus_len_err=[];
      nucleus_ori=[];
      nucleus_ori_err=[];
      
      soma_area=[];
      soma_area_err=[];
      soma_len=[];
      soma_len_err=[];
      soma_ori=[];
      soma_ori_err=[];
      
      cluster_names={};
      for i=1:length(layer_6)
         mask=imread(fullfile(output_folder,'hulls',strcat('hull_cluster_',num2str(layer_6(i)),'.png')));
         ids=[];
         for j=1:size(xc,1)
            if mask(yc(j),xc(j))>0
                ids=[ids;j];
            end
         end
        sqrt_len_=sqrt(length(ids)); 
        feature_idx=1;
        nucleus_area=[nucleus_area;mean(neurons_morphological_features(ids,feature_idx))];
        nucleus_area_err=[nucleus_area_err;std(neurons_morphological_features(ids,feature_idx))/sqrt_len_];
        %nucleus lengths
        feature_idx=5;
        nucleus_len=[nucleus_len;mean(neurons_morphological_features(ids,feature_idx))];
        nucleus_len_err=[nucleus_len_err;std(neurons_morphological_features(ids,feature_idx))/sqrt_len_];
        %nucleus orientations
        feature_idx=4;
        nucleus_ori=[nucleus_ori;mean(neurons_morphological_features(ids,feature_idx))];
        nucleus_ori_err=[nucleus_ori_err;std(neurons_morphological_features(ids,feature_idx))/sqrt_len_];
        %soma areas
        feature_idx=6;
        soma_area=[soma_area;mean(neurons_morphological_features(ids,feature_idx))];
        soma_area_err=[soma_area_err;std(neurons_morphological_features(ids,feature_idx))/sqrt_len_];
        %soma lengths
        feature_idx=10;
        soma_len=[soma_len;mean(neurons_morphological_features(ids,feature_idx))];
        soma_len_err=[soma_len_err;std(neurons_morphological_features(ids,feature_idx))/sqrt_len_];
        %soma orientations
        feature_idx=9;
        soma_ori=[soma_ori;mean(neurons_morphological_features(ids,feature_idx))];
        soma_ori_err=[soma_ori_err;std(neurons_morphological_features(ids,feature_idx))/sqrt_len_];
        cluster_names{i}=strcat('Cluster Number ',num2str(layer_6(i)));
      end
  cluster_names= categorical(cluster_names);
  clf;
  plot1=subplot(2,3,1);
  bar(cluster_names,nucleus_area);
  hold on
  er=errorbar(cluster_names,nucleus_area,nucleus_area_err,nucleus_area_err);
  er.Color = [0 0 0];                            
  er.LineStyle = 'none'; 
  title('Nucleus Area');
  ylim(plot1,[0 1300]);
  
  plot2=subplot(2,3,2);
  bar(cluster_names,nucleus_len);
  hold on
  er=errorbar(cluster_names,nucleus_len,nucleus_len_err,nucleus_len_err);
  er.Color = [0 0 0];                            
  er.LineStyle = 'none'; 
  title('Nucleus Diameter');
  ylim(plot2,[0 100]);
  
  plot3=subplot(2,3,3);
  bar(cluster_names,nucleus_ori);
  hold on
  er=errorbar(cluster_names,nucleus_ori,nucleus_ori_err,nucleus_ori_err);
  er.Color = [0 0 0];                            
  er.LineStyle = 'none'; 
  title('Nucleus Orientation');
  ylim(plot3,[0 4]);
  
  plot4=subplot(2,3,4);
  bar(cluster_names,soma_area);
  hold on
  er=errorbar(cluster_names,soma_area,soma_area_err,soma_area_err);
  er.Color = [0 0 0];                            
  er.LineStyle = 'none'; 
  title('Soma Area');
  ylim(plot4,[0 1300]);
  
  plot5=subplot(2,3,5);
  bar(cluster_names,soma_len);
  hold on
  er=errorbar(cluster_names,soma_len,soma_len_err,soma_len_err);
  er.Color = [0 0 0];                            
  er.LineStyle = 'none'; 
  title('Soma Diameter');
  ylim(plot5,[0 100]);
  
  plot6=subplot(2,3,6);
  bar(cluster_names,soma_ori);
  hold on
  er=errorbar(cluster_names,soma_ori,soma_ori_err,soma_ori_err);
  er.Color = [0 0 0];                            
  er.LineStyle = 'none'; 
  title('Soma Orientation');
  ylim(plot6,[0 4]);
  
  saveas(gcf,fullfile(output_folder,'profiling','layer_6_cluster_neuron_profiling.png'));
  end

  time_elapsed=toc;
  disp(strcat('SUBLAYER MORPHOLOGICAL PROFILING DONE in : ',num2str(time_elapsed),' seconds'));
  
  
end

