function sublayer_profile_cells(classification_table,output_folder,preds_clean, call, layer_1,layer_23,layer_4,layer_5,layer_6,healthy)
           
  tic
  if ~exist(fullfile(output_folder,'profiling'), 'dir')
       mkdir(fullfile(output_folder,'profiling'))
  end
  um_per_pixel=0.325;
  umsq_to_mmsq=1000*1000;
%     Transform area from px*px to um*um based on px/um ratio
%     :param area_pixel: area in pixel
%     :param um_per_pixel: px/um ratio
%     :return:
%     """
%     return area_pixel * (um_per_pixel**2)

  xc=classification_table.centroid_x;
  yc=classification_table.centroid_y;
  
  x1=min(call(1,:));
  x2=max(call(1,:));
  
  y1=min(call(2,:));
  y2=max(call(2,:));
  
  %% LAYER 1
  if ~isempty(layer_1)
      pop=[];
      cluster_names={};
      for i=1:length(layer_1)
         mask=imread(fullfile(output_folder,'hulls',strcat('hull_cluster_',num2str(layer_1(i)),'.png')));
         ids=[];
         for j=1:size(xc,1)
            if yc(j)>=y1 && yc(j)<=y2 && xc(j)>=x1 && xc(j)<=x2
                if mask(yc(j),xc(j))>0
                    ids=[ids;j];
                end
            end
         end
         NeuNs=classification_table.NeuN(ids);
         S100s=classification_table.S100(ids);
         if healthy==0
            IBA1s=classification_table.Iba1(ids);
         else
             IBA1s=classification_table.IBA1(ids);
         end
         RECA1s=classification_table.RECA1(ids);
         Olig2s=classification_table.Olig2(ids);
         area=sum(sum(mask>0))*(um_per_pixel^2);
         layer_pop=[sum(NeuNs)/area, sum(S100s)/area, sum(IBA1s)/area, sum(RECA1s)/area, sum(Olig2s)/area];
         pop=[pop;layer_pop*umsq_to_mmsq];
         cluster_names{i}=strcat('Cluster Number ',num2str(layer_1(i)));
      end

      cluster_names= categorical(cluster_names);
      clf;
      
      if healthy==0
          bar(cluster_names,pop);
          lgd=legend('NeuN','S100','IBA1','RECA1','Olig2');
          lgd.Location='northeast';
          ylabel('Density (per mm^{2})');
      else
          bar(cluster_names,pop(:,1:4));
          lgd=legend('NeuN','S100','IBA1','RECA1');
          lgd.Location='northeast';
          ylabel('Density (per mm^{2})');
      end
      saveas(gcf,fullfile(output_folder,'profiling','layer_1_cluster_profiling.png'));
  end
  
  %% LAYER 2+3
  if ~isempty(layer_23)
      pop=[];
      cluster_names={};
      for i=1:length(layer_23)
         mask=imread(fullfile(output_folder,'hulls',strcat('hull_cluster_',num2str(layer_23(i)),'.png')));
         ids=[];
         for j=1:size(xc,1)
            if yc(j)>=y1 && yc(j)<=y2 && xc(j)>=x1 && xc(j)<=x2
                if mask(yc(j),xc(j))>0
                    ids=[ids;j];
                end
            end
         end
         NeuNs=classification_table.NeuN(ids);
         S100s=classification_table.S100(ids);
         if healthy==0
            IBA1s=classification_table.Iba1(ids);
         else
             IBA1s=classification_table.IBA1(ids);
         end
         RECA1s=classification_table.RECA1(ids);
         Olig2s=classification_table.Olig2(ids);
         area=sum(sum(mask>0))*(um_per_pixel^2);
         layer_pop=[sum(NeuNs)/area, sum(S100s)/area, sum(IBA1s)/area, sum(RECA1s)/area, sum(Olig2s)/area];
         pop=[pop;layer_pop*umsq_to_mmsq];
         cluster_names{i}=strcat('Cluster Number ',num2str(layer_23(i)));
      end

      cluster_names= categorical(cluster_names);
      clf;
      
      if healthy==0
          bar(cluster_names,pop);
          lgd=legend('NeuN','S100','IBA1','RECA1','Olig2');
          lgd.Location='northeast';
          ylabel('Density (per mm^{2})');
      else
          bar(cluster_names,pop(:,1:4));
          lgd=legend('NeuN','S100','IBA1','RECA1');
          lgd.Location='northeast';
          ylabel('Density (per mm^{2})');
      end
      saveas(gcf,fullfile(output_folder,'profiling','layer_23_cluster_profiling.png'));
  end
  
  %% LAYER 4
  
  if ~isempty(layer_4)
      pop=[];
      cluster_names={};
      for i=1:length(layer_4)
         mask=imread(fullfile(output_folder,'hulls',strcat('hull_cluster_',num2str(layer_4(i)),'.png')));
         ids=[];
         for j=1:size(xc,1)
            if yc(j)>=y1 && yc(j)<=y2 && xc(j)>=x1 && xc(j)<=x2
                if mask(yc(j),xc(j))>0
                    ids=[ids;j];
                end
            end
         end
         NeuNs=classification_table.NeuN(ids);
         S100s=classification_table.S100(ids);
         if healthy==0
            IBA1s=classification_table.Iba1(ids);
         else
             IBA1s=classification_table.IBA1(ids);
         end
         RECA1s=classification_table.RECA1(ids);
         Olig2s=classification_table.Olig2(ids);
         area=sum(sum(mask>0))*(um_per_pixel^2);
         layer_pop=[sum(NeuNs)/area, sum(S100s)/area, sum(IBA1s)/area, sum(RECA1s)/area, sum(Olig2s)/area];
         pop=[pop;layer_pop*umsq_to_mmsq];
         cluster_names{i}=strcat('Cluster Number ',num2str(layer_4(i)));
      end

      cluster_names= categorical(cluster_names);
      clf;
      
      if healthy==0
          bar(cluster_names,pop);
          lgd=legend('NeuN','S100','IBA1','RECA1','Olig2');
          lgd.Location='northeast';
          ylabel('Density (per mm^{2})');
      else
          bar(cluster_names,pop(:,1:4));
          lgd=legend('NeuN','S100','IBA1','RECA1');
          lgd.Location='northeast';
          ylabel('Density (per mm^{2})');
      end
      saveas(gcf,fullfile(output_folder,'profiling','layer_4_cluster_profiling.png'));
  end
  
  %% LAYER 5
  
  if ~isempty(layer_5)
      pop=[];
      cluster_names={};
      for i=1:length(layer_5)
         mask=imread(fullfile(output_folder,'hulls',strcat('hull_cluster_',num2str(layer_5(i)),'.png')));
         ids=[];
         for j=1:size(xc,1)
            if yc(j)>=y1 && yc(j)<=y2 && xc(j)>=x1 && xc(j)<=x2
                if mask(yc(j),xc(j))>0
                    ids=[ids;j];
                end
            end
         end
         NeuNs=classification_table.NeuN(ids);
         S100s=classification_table.S100(ids);
         if healthy==0
            IBA1s=classification_table.Iba1(ids);
         else
             IBA1s=classification_table.IBA1(ids);
         end
         RECA1s=classification_table.RECA1(ids);
         Olig2s=classification_table.Olig2(ids);
         area=sum(sum(mask>0))*(um_per_pixel^2);
         layer_pop=[sum(NeuNs)/area, sum(S100s)/area, sum(IBA1s)/area, sum(RECA1s)/area, sum(Olig2s)/area];
         pop=[pop;layer_pop*umsq_to_mmsq];
         cluster_names{i}=strcat('Cluster Number ',num2str(layer_5(i)));
      end

      cluster_names= categorical(cluster_names);
      clf;
      
      if healthy==0
          bar(cluster_names,pop);
          lgd=legend('NeuN','S100','IBA1','RECA1','Olig2');
          lgd.Location='northeast';
          ylabel('Density (per mm^{2})');
      else
          bar(cluster_names,pop(:,1:4));
          lgd=legend('NeuN','S100','IBA1','RECA1');
          lgd.Location='northeast';
          ylabel('Density (per mm^{2})');
      end
      saveas(gcf,fullfile(output_folder,'profiling','layer_5_cluster_profiling.png'));
  end
  
  %% LAYER 6
  
  if ~isempty(layer_6)
      pop=[];
      cluster_names={};
      for i=1:length(layer_6)
         mask=imread(fullfile(output_folder,'hulls',strcat('hull_cluster_',num2str(layer_6(i)),'.png')));
         ids=[];
         for j=1:size(xc,1)
            if yc(j)>=y1 && yc(j)<=y2 && xc(j)>=x1 && xc(j)<=x2
                if mask(yc(j),xc(j))>0
                    ids=[ids;j];
                end
            end
         end
         NeuNs=classification_table.NeuN(ids);
         S100s=classification_table.S100(ids);
         if healthy==0
            IBA1s=classification_table.Iba1(ids);
         else
             IBA1s=classification_table.IBA1(ids);
         end
         RECA1s=classification_table.RECA1(ids);
         Olig2s=classification_table.Olig2(ids);
         area=sum(sum(mask>0))*(um_per_pixel^2);
         layer_pop=[sum(NeuNs)/area, sum(S100s)/area, sum(IBA1s)/area, sum(RECA1s)/area, sum(Olig2s)/area];
         pop=[pop;layer_pop*umsq_to_mmsq];
         cluster_names{i}=strcat('Cluster Number ',num2str(layer_6(i)));
      end

      cluster_names= categorical(cluster_names);
      clf;
      
      if healthy==0
          bar(cluster_names,pop);
          lgd=legend('NeuN','S100','IBA1','RECA1','Olig2');
          lgd.Location='northeast';
          ylabel('Density (per mm^{2})');
      else
          bar(cluster_names,pop(:,1:4));
          lgd=legend('NeuN','S100','IBA1','RECA1');
          lgd.Location='northeast';
          ylabel('Density (per mm^{2})');
      end
      saveas(gcf,fullfile(output_folder,'profiling','layer_6_cluster_profiling.png'));
  end
  
  time_elapsed=toc;
  disp(strcat(' SUBLAYER CELL PROFILING DONE in : ',num2str(time_elapsed),' seconds'));
    
end

