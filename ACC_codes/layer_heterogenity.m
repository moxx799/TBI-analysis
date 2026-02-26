function layer_heterogenity(im, layer_ids,centroids,preds,neurons_morphological_features,lbl,output_folder)
 
  plotColors = jet(length(layer_ids));
 
  close all
  if ~isfolder(fullfile(output_folder,'profiling'))
      mkdir(fullfile(output_folder,'profiling'));
  end
  
  tic
  
  xc=centroids(1,:);
  yc=centroids(2,:);
  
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
  
  depth=[];
  depth_err=[];
  
  density=[];
  density_err=[];
  
  um_per_pixel=0.325;
  umsq_to_mmsq=1000*1000;
  
  
  
  for i=1:size(layer_ids,2)
      clf;
      imshow(im);
      hold on;
      ids=find(preds==layer_ids(i));
      p_id=plot(centroids(1,ids),centroids(2,ids),'o','Color',plotColors(i,:),'MarkerSize',2,'DisplayName',strcat('Cluster ',num2str(layer_ids(i))));
      set(p_id, 'markerfacecolor', get(p_id, 'color'));
      sqrt_len=sqrt(length(ids(i)));
      
      feature_idx=1;
      
      nucleus_area=[nucleus_area;um_per_pixel*um_per_pixel*mean(neurons_morphological_features(ids,feature_idx))];
      nucleus_area_err=[nucleus_area_err;um_per_pixel*um_per_pixel*std(neurons_morphological_features(ids,feature_idx))/sqrt_len];
      
      feature_idx=3;
      
      nucleus_len=[nucleus_len;um_per_pixel*mean(neurons_morphological_features(ids,feature_idx))];
      nucleus_len_err=[nucleus_len_err;um_per_pixel*std(neurons_morphological_features(ids,feature_idx))/sqrt_len];
      
      feature_idx=2;
      
      nuclues_angles=abs(rad2deg(neurons_morphological_features(ids,feature_idx)));
      nucleus_ori=[nucleus_ori;mean(abs(rad2deg(neurons_morphological_features(ids,feature_idx))))];
      nucleus_ori_err=[nucleus_ori_err;std(abs(rad2deg(neurons_morphological_features(ids,feature_idx))))/sqrt_len];
      
      feature_idx=4;
      
      soma_area=[soma_area;um_per_pixel*um_per_pixel*mean(neurons_morphological_features(ids,feature_idx))];
      soma_area_err=[soma_area_err;um_per_pixel*um_per_pixel*std(neurons_morphological_features(ids,feature_idx))/sqrt_len];
      
      feature_idx=6;
      
      soma_len=[soma_len;um_per_pixel*mean(neurons_morphological_features(ids,feature_idx))];
      soma_len_err=[soma_len_err;um_per_pixel*std(neurons_morphological_features(ids,feature_idx))/sqrt_len];
      
      feature_idx=5;
      
      soma_ori=[soma_ori;mean(abs(rad2deg(neurons_morphological_features(ids,feature_idx))))];
      soma_ori_err=[soma_ori_err;std(abs(rad2deg(neurons_morphological_features(ids,feature_idx))))/sqrt_len];
      
      feature_idx=7;
      depth=[depth;um_per_pixel*mean(neurons_morphological_features(ids,feature_idx))];
      depth_err=[depth_err;um_per_pixel*std(neurons_morphological_features(ids,feature_idx))/sqrt_len];

      %density
      feature_idx=9;
      density=[density;mean(neurons_morphological_features(ids,feature_idx))];
      density_err=[density_err;std(neurons_morphological_features(ids,feature_idx))/sqrt_len];
      
      cluster_names{i}=strcat('Cluster ',num2str(layer_ids(i)));
      legend
        saveas(gcf,fullfile(output_folder,'profiling',strcat('clusters_for_layer_',lbl,'_cluster_',num2str(layer_ids(i)),'.png')));
  
  end
  %Plot nucleus area (1), nuclues length (5), nucleus eccentricity (3), nuclues orientation (4)
  % soma_area (6), soma_length (10), soma eccentricity (8), soma orientation(9),
  %cortical depth (16), and density (18)
  % plotting std dev and mean
  %nucleus areas
  
  close all;
  layers= categorical(cluster_names);
   
  plot1=subplot(2,4,1);
  bar(layers,nucleus_area);
  hold on
  er=errorbar(layers,nucleus_area,nucleus_area_err,nucleus_area_err);
  er.Color = [0 0 0];                            
  er.LineStyle = 'none'; 
  title('Nucleus Area (\mum^{2})');
  ylim(plot1,[0 400]);
  
  plot2=subplot(2,4,2);
  bar(layers,nucleus_len);
  hold on
  er=errorbar(layers,nucleus_len,nucleus_len_err,nucleus_len_err);
  er.Color = [0 0 0];                            
  er.LineStyle = 'none'; 
  title('Nucleus Diameter (\mum)');
  ylim(plot2,[0 80]);
  
  plot3=subplot(2,4,3);
  bar(layers,nucleus_ori);
  hold on
  er=errorbar(layers,nucleus_ori,nucleus_ori_err,nucleus_ori_err);
  er.Color = [0 0 0];                            
  er.LineStyle = 'none'; 
  title('Nucleus Orientation (\circ)');
  ylim(plot3,[0 100]);
  
  plot4=subplot(2,4,4);
  bar(layers,depth);
  hold on
  er=errorbar(layers,depth,depth_err,depth_err);   
  er.Color = [0 0 0]; 
  er.LineStyle = 'none'; 
  title('Cortical Depth (\mum)');
  ylim(plot4,[0 2200]);
  
  plot4=subplot(2,4,5);
  bar(layers,soma_area);
  hold on
  er=errorbar(layers,soma_area,soma_area_err,soma_area_err);
  er.Color = [0 0 0];                            
  er.LineStyle = 'none'; 
  title('Soma Area (\mum^{2})');
  ylim(plot4,[0 400]);
  
  plot5=subplot(2,4,6);
  bar(layers,soma_len);
  hold on
  er=errorbar(layers,soma_len,soma_len_err,soma_len_err);
  er.Color = [0 0 0];                            
  er.LineStyle = 'none'; 
  title('Soma Diameter (\mum)');
  ylim(plot5,[0 80]);
  
  plot6=subplot(2,4,7);
  bar(layers,soma_ori);
  hold on
  er=errorbar(layers,soma_ori,soma_ori_err,soma_ori_err);
  er.Color = [0 0 0];                            
  er.LineStyle = 'none'; 
  title('Soma Orientation (\circ)');
  ylim(plot6,[0 100]);
  
  plot6=subplot(2,4,8);
  bar(layers,density);
  hold on
  er=errorbar(layers,density,density_err,density_err);
  er.Color = [0 0 0];                            
  er.LineStyle = 'none'; 
  title('Relative Density');
  ylim(plot6,[0 300]);
  
  saveas(gcf,fullfile(output_folder,'profiling',strcat('cluster_profiling_',lbl,'.png')));
  time_elapsed=toc;
  disp(strcat('CELL PROFILING DONE for ',lbl, 'in: ',num2str(time_elapsed),' seconds'));
  
  
end

