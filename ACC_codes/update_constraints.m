function [ML_full,CL_full]=update_constraints(ML,CL, ML_new,CL_new)
 %ML update
 %only works if ML_new and CL_new each have only two points
 %if new ML constraints is not empty
 if size(ML_new,1)
  Z = cellfun(@(x)reshape(x,[],1),ML_new,'un',0);
  out = cell2mat(Z)';
  
    mapping_indices=containers.Map;
    k=1;
    for i=1:size(out,1)
        mapping_indices(num2str(out(i,1)))=k;
        mapping_indices(num2str(out(i,2)))=k+1;
        k=k+2;
    end
    testkeys=keys(mapping_indices);
    %Keys are the ids in ML, values are graph values
    %don't change Graph
    
    %change indices for graph creation
    for i=1:size(out,1)
        s(i)=mapping_indices(num2str(out(i,1)));
        t(i)=mapping_indices(num2str(out(i,2)));
    end
    
  G=graph(s,t);
  
  for i=1:numel(ML_new)
      ids=ML_new{i};
      %try finding if the new indices already exist
      if ismember(ids(1),[ML{:}]) 
          %update to that ML
          k=1;
          k_=1;
          while k<=numel(ML)
              if ismember(ids(1),ML{k})
                  k_=k;
              end
              k=k+1;
          end
          curr_elems=ML{k_};
          ML{k_,:}=[curr_elems,ids(1),ids(2)];
      else
          if ismember(ids(2),[ML{:}])
              k=1; 
              k_=1;
              while k<=numel(ML)
                  if ismember(ids(2),ML{k})
                      k_=k;
                  end
                  k=k+1;
              end
              curr_elems=ML{k_};
              ML{k_,:}=[curr_elems,ids(1),ids(2)];
          else
              if ~ismember(ids(1),[ML{:}]) && ~ismember(ids(2),[ML{:}])
                  %find all the elements it is connected to
                  elements1=dfsearch(G,mapping_indices(num2str(ids(1))));
                  elements2=dfsearch(G,mapping_indices(num2str(ids(2))));
                  elements=union(elements1,elements2);
                  cnt=1;
                  found=0;
                  k_=numel(ML)+1;
                  while cnt<length(elements) && found==0
                      testind= cellfun(@(x)isequal(x,elements(cnt)),values(mapping_indices));
                      val=str2double(testkeys(testind));
                      if ismember(val,[ML{:}])
                          found=1;
                          k=1; 
                          while k<=numel(ML)
                              if ismember(val,ML{k})
                                  k_=k;
                              end
                              k=k+1;
                          end
                      end
                      cnt=cnt+1;
                  end
                 val_elems=[];
                 for cnt=1:length(elements)
                    testind= cellfun(@(x)isequal(x,elements(cnt)),values(mapping_indices));
                    val_elems=[val_elems,str2double(testkeys(testind))];
                 end
                 if found==1
                    curr_elems=ML{k_};   
                    ML{k_,:}=[curr_elems,val_elems];
                 else
                     ML{k_,:}=val_elems;
                 end
              end
          end
       end
  end
 end
 
 if size(CL_new,1)
  %CL update
  Z = cellfun(@(x)reshape(x,[],1),CL_new,'un',0);
  out = cell2mat(Z)';
  
    mapping_indices=containers.Map;
    k=1;
    for i=1:size(out,1)
        mapping_indices(num2str(out(i,1)))=k;
        mapping_indices(num2str(out(i,2)))=k+1;
        k=k+2;
    end
    testkeys=keys(mapping_indices);
    %Keys are the ids in ML, values are graph values
    %don't change Graph
    
    %change indices for graph creation
    for i=1:size(out,1)
        s(i)=mapping_indices(num2str(out(i,1)));
        t(i)=mapping_indices(num2str(out(i,2)));
    end
    
  G=graph(s,t);
  
  for i=1:numel(CL_new)
      ids=CL_new{i};
      if ismember(ids(1),[CL{:}]) 
          %update to that ML
          k=1; 
          while k<=numel(CL)
              if ismember(ids(1),CL{k})
                  k_=k;
              end
              k=k+1;
          end
          curr_elems=CL{k_};
          CL{k_,:}=[curr_elems,ids(1),ids(2)];
      else
          if ismember(ids(2),[CL{:}])
              k=1; 
              while k<=numel(CL)
                  if ismember(ids(2),CL{k})
                      k_=k;
                  end
                  k=k+1;
              end
              curr_elems=CL{k_};
              CL{k_,:}=[curr_elems,ids(1),ids(2)];
          else
              if ~ismember(ids(1),[CL{:}]) && ~ismember(ids(2),[CL{:}])
                  elements1=dfsearch(G,mapping_indices(num2str(ids(1))));
                  elements2=dfsearch(G,mapping_indices(num2str(ids(2))));
                  elements=union(elements1,elements2);
                  cnt=1;
                  found=0;
                  k_=numel(CL)+1;
                  while cnt<length(elements) && found==0
                      testind= cellfun(@(x)isequal(x,elements(cnt)),values(mapping_indices));
                      val=str2double(testkeys(testind));
                      if ismember(val,[CL{:}])
                          found=1;
                          k=1; 
                          while k<=numel(CL)
                              if ismember(val,ML{k})
                                  k_=k;
                              end
                              k=k+1;
                          end
                      end
                      cnt=cnt+1;
                  end
                 val_elems=[];
                 for cnt=1:length(elements)
                    testind= cellfun(@(x)isequal(x,elements(cnt)),values(mapping_indices));
                    val_elems=[val_elems,str2double(testkeys(testind))];
                 end
                 if found==1
                    curr_elems=CL{k_};   
                    CL{k_,:}=[curr_elems,val_elems];
                 else
                     CL{k_,:}=val_elems;
                 end
              end
          end
       end
  end
 end
 
  %reordering ML and CL
  %this part has the bug
  ml_id=0;
  cl_id=0;
  
  ml_full_cnt=0;
  cl_full_cnt=0;
  %first fill all MLs
  CL_ids_used=[];
  while ml_id<numel(ML)
      found=0;
      ml_id=ml_id+1;
      ids_ML=ML{ml_id};
      if any(ismember(ids_ML,[CL{:}]))
          % if a matching cannot-link, same index 
          for j=1:numel(CL)
              if any(ismember(CL{j},ML{ml_id}))
                  k_=j;
                  found=1;
              end
          end
          if found==1
              ml_full_cnt=ml_full_cnt+1;
              cl_full_cnt=cl_full_cnt+1;
              %these lines hvae error, saying that the index is out of size
              ML_full{ml_full_cnt,:}=ids_ML;
              CL_full{cl_full_cnt,:}=CL{k_};
              CL_ids_used=[CL_ids_used,k_];
          end
    %           ml_full_cnt=ml_full_cnt+1;
%           cl_full_cnt=cl_full_cnt+1;
      else        
          ml_full_cnt=ml_full_cnt+1;
          cl_full_cnt=cl_full_cnt+1;
          %if none is matched, add ML and zero the CL
          ML_full{ml_full_cnt,:}=ids_ML;
          CL_full{cl_full_cnt,:}=[];
%           ml_full_cnt=ml_full_cnt+1;
%           cl_full_cnt=cl_full_cnt+1;
      end
      %ml_id=ml_id+1;    
  end
  
   %fill the remaning CL_ids
  for i=1:numel(CL)
      if size(CL{i},1)>0
        if ~ismember(i,CL_ids_used) %if not filled, then fill
            ml_full_cnt=ml_full_cnt+1;
            cl_full_cnt=cl_full_cnt+1;
            ML_full{ml_full_cnt,:}=[];
            CL_full{cl_full_cnt,:}=CL{i};
        end
      end
  end
  
  end
  


