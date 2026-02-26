function [class_id, K_plus, K_record, mean_record, covariance_record, lP_record, alpha_record] = ...
    ss_gibbs_sampler(data,trainy,options)

% Semi-supervised Gibbs sampler
% Initilizae unlabeled data to random tables.
% Input: data consists of labeled data and unlabeled data
% Modified by Hao Wu


% Set parameters
if isfield( options, 'num_sweeps' )
    num_sweeps = options.num_sweeps;
else
    num_sweeps = 1000;
end
if isfield( options, 'init_num_clusters' )
    init_num_clusters = options.init_num_clusters;
else
    init_num_clusters = 20;
end
if isfield( options, 'alpha' )
    alpha = options.alpha;
else
    alpha = 1;
end
% set alpha gamma prior parameters
if isfield( options, 'a_0' ) 
    a_0 = options.a_0;
else
    a_0 = 10^-10;
end
if isfield( options, 'b_0' )
    b_0 = options.b_0;
else
    b_0 = 10^-10;
end
% set normal inverse wishart hyper parameters
if isfield( options, 'mu_0' )
    mu_0 = options.mu_0;
else
    mu_0 = zeros(size(data(:,1)));
end
if isfield( options, 'k_0' )
    k_0 = options.k_0;
else 
    k_0 = 1;
end
if isfield( options, 'v_0' )
    v_0 = options.v_0;
else
    v_0 = size(data(:,1),1);
end
if isfield( options, 'lambda_0' )
    lambda_0 = options.lambda_0;
else
    lambda_0 = eye(size(data(:,1),1))*0.1;
end
if isfield( options, 'GRAPHICS' )
    GRAPHICS = options.GRAPHICS;
else
    GRAPHICS = 1;
end


% initialize
[D N] = size(data);
y = data;
% phi = cell(num_sweeps,1);
mean_record = cell(num_sweeps,1);
covariance_record = cell(num_sweeps,1);
inv_covariance_record = cell(num_sweeps,1);
class_id = zeros(N,num_sweeps);
K_record = zeros(num_sweeps,1);
alpha_record = zeros(num_sweeps,1);
lP_record = zeros(num_sweeps,1);

% table initialization
class_id(:,1) = ceil(init_num_clusters*rand(N,1));
%%%
class_id(1:length(trainy),1) = trainy;
% class_id(length(trainy)+1:end,1) = length(unique(trainy))+1;
%%%


K_plus = length(unique(class_id(:,1)));
K_record(1,1) = K_plus;
for k=1:K_plus
    ids = find(class_id(:,1)==k);
    X_k = y(:,ids)';
    mean_record{1}(:,k) = mean(X_k)';
%     covariance_record{1} = zeros(D,D,length(ids));
    covariance_record{1}(:,:,k) = cov(X_k)+1e-4*eye(D);
%     inv_covariance_record{1} = zeros(D,D,1);
    inv_covariance_record{1}(:,:,k) = inv(covariance_record{1}(:,:,k));
end
% compute the log likelihood
lp = lp_crp(class_id(:,1),alpha);
for k=1:K_plus
    class_k_datapoint_indexes = find(class_id(:,1)==k);
    
    lp= lp + sum(fvnlp(y(:,class_k_datapoint_indexes),...
        mean_record{1}(:,k),covariance_record{1}(:,:,k)));
    
    mu = mean_record{1}(:,k);
    sigma = covariance_record{1}(:,:,k);
    lp = lp + lpnormalinvwish(mu,sigma,mu_0,k_0,v_0,lambda_0);
end
lP_record(1) = lp;


% run the Gibbs sampler
for sweep = 2:num_sweeps
    if options.display
        disp(['Gibbs Sampler Sweep ' num2str(sweep) '/' num2str(num_sweeps)...
            ':' ' K_plus = ' num2str(K_plus)]);
    end
    
    
    mean_record{sweep} = mean_record{sweep-1};
    covariance_record{sweep} = covariance_record{sweep-1};
    inv_covariance_record{sweep} = inv_covariance_record{sweep-1};
    class_id(:,sweep) = class_id(:,sweep-1);

    % for each datapoint, unseat it and reseat it, potentially generating a
    % new table
    for i=1+length(trainy):N % 
        m_k = zeros(K_plus,1);  % # of data points with same class label k

        % compute the CRP prior
        for k=1:K_plus
            if(k>K_plus)
                break;
            end
            m_k(k) = length(find(class_id(:,sweep)==k));  
            if(class_id(i,sweep)==k)
                m_k(k) = m_k(k)-1;
                if(m_k(k)==0)
                    % delete

                    mean_record{sweep} = mean_record{sweep}(:,[1:k-1 k+1:end]);
                    covariance_record{sweep} = covariance_record{sweep}(:,:,[1:k-1 k+1:end]);
                    inv_covariance_record{sweep} = inv_covariance_record{sweep}(:,:,[1:k-1 k+1:end]);
                    for j=k:K_plus 
                        change_inds = find(class_id(:,sweep)==j);
                        class_id(change_inds,sweep) = j-1;
                    end
                    K_plus = K_plus-1;
                    m_k = m_k(1:end-1);
                end
            end
        end

        % sneakily add on the new table generation prior prob to the vec.
        prior = [m_k; alpha]/(N-1+alpha);   
        likelihood = zeros(length(prior)-1,1);

        % compute the per class data likelihood p(x_i|g_i,\Theta)
        for l = 1:length(likelihood)
            %             likelihood(l) = lp(temp{l},y(:,i));
            %                 [p lp] = p(temp{l},y(:,i));
            %                 lp = fvnlp(y(:,1),temp{l}.mean, temp{l}.covariance);
            %                 lp = fvnlp(y(:,i),mean_record{sweep}(:,l),covariance_record{sweep}(:,:,l));
            l1 = y(:,i)-mean_record{sweep}(:,l);
            lp = -l1'*inv_covariance_record{sweep}(:,:,l)*l1/2-.5*log(det(covariance_record{sweep}(:,:,l)))-(D/2)*log(2*pi);
            if ~isreal(lp)
                lp = real(lp);
            end
            if isnan(lp)
                lp = eps;
            end
            likelihood(l) = lp;
        end

        % do Monte Carlo integration to get prob. of new table
        % current code uses one sample njk=1:1 to estimate integrand
        new_table_likelihood = 0;
        %         for(njk=1:1)
        new_table_covariance = iwishrnd(lambda_0, v_0)+1e-3*eye(D);
        new_table_mean = mvnrnd(mu_0',new_table_covariance'/k_0)';
        %             new_table_density = gaussian(new_table_mean,new_table_covariance);

        %             new_table_likelihood =
        %             new_table_likelihood+lp(new_table_density,y(:,i));
        %             [p lp] = p(new_table_density,y(:,i));
        l1 = y(:,i)-new_table_mean;
        inverse_new_table_covariance = inv(new_table_covariance);
        new_table_likelihood = new_table_likelihood ... 
            -l1'*inverse_new_table_covariance*l1/2-.5*log(det(new_table_covariance))-(D/2)*log(2*pi);  %%Gaussian
        if ~isreal(new_table_likelihood)
            new_table_likelihood = real(new_table_likelihood);
        end
        if isnan(new_table_likelihood)
            new_table_likelihood = eps;
        end	    
        %             new_table_likelihood = new_table_likelihood+fvnlp(y(:,i),new_table_mean, new_table_covariance);
        %         end

        %         new_table_likelihood = new_table_likelihood/1;        
        likelihood = [likelihood; new_table_likelihood];
        likelihood = exp(likelihood-max(likelihood));%/sum(exp(likelihood-max(likelihood)));
        likelihood = likelihood/sum(likelihood);
        if(sum(likelihood~=0)==0)
            likelihood = likelihood + eps;
        end
        % compute the posterior over seating assignment for datum i
        temp = prior.*likelihood;
        temp = temp/sum(temp);

        cdf = cumsum(temp);
        rn = rand;
        new_class_id = min(find((cdf>rn)==1));
        %%[max_temp new_class_id] = max(temp);
        
        %         picker = multinomial(temp);
        %         new_class_id = sample(picker,1);

        % if the new table was chosen, add it to the list of tables a
        % datum can sit at
        if(new_class_id == K_plus+1)

            mean_record{sweep} = [mean_record{sweep} new_table_mean];
            covariance_record{sweep}(:,:,new_class_id) =  new_table_covariance;
            inv_covariance_record{sweep}(:,:,new_class_id) =  inv(new_table_covariance);
            K_plus = K_plus+1;
        end
        
        try
            % record the new table
            class_id(i,sweep) = new_class_id;
        catch
            prior
            likelihood
        end

    end
    
    class_id(1:length(trainy),sweep) = trainy;

    % flag to set whether to use a normal inverse wishart prior
    % or a Jeffries non-informative prior...  the Jeffries prior is not
    % tested
    NIW = 1;

    for k=1:K_plus
        class_k_datapoint_indexes = find(class_id(:,sweep)==k);
        N_this_class = length(class_k_datapoint_indexes);
        if N_this_class>1
            S = cov(y(:,class_k_datapoint_indexes)')'*(N_this_class-1);%+1e-4*eye(D)
            y_bar = mean(y(:,class_k_datapoint_indexes)')';
            mu_n = (N_this_class*y_bar+k_0*mu_0)/(k_0+N_this_class);
            if(NIW)
                lambda_n = lambda_0 + ...
                    (k_0*N_this_class)/(k_0+N_this_class)*...
                    ((y_bar-mu_0)*(y_bar-mu_0)')+S;

                k_n = k_0 + N_this_class;
                v_n = v_0 + N_this_class;
                % sample the new covariance and mean from the joint posterior
                new_covariance = iwishrnd(lambda_n, v_n)+1e-3*eye(D);
                new_mean = mvnrnd(mu_n',new_covariance'/k_n)';
            else
                new_covariance = iwishrnd(S,N_this_class-1);
                new_mean = mvnrnd(mean(y(:,class_k_datapoint_indexes)')',...
                    new_covariance'/N_this_class)';
            end
            mean_record{sweep}(:,k) = new_mean;
            covariance_record{sweep}(:,:,k) = new_covariance;
            inv_covariance_record{sweep}(:,:,k) = inv(new_covariance);
        else
            covariance_record{sweep}(:,:,k) = iwishrnd(lambda_0, v_0)+1e-3*eye(D);
            inv_covariance_record{sweep}(:,:,k) = inv(covariance_record{sweep}(:,:,k));
            mean_record{sweep}(:,k) = mvnrnd(mu_0',covariance_record{sweep}(:,:,k)/k_0)';
        end
    end



    
    
%     METROPOLISALPHA = 1;
%     % I could not get the Gibbs sampler for alpha to work.
%     if(~METROPOLISALPHA)
%     %sample alpha
%         nu = betarnd(alpha+1,N);
%         a = 1;
%         b = 1;
%         % this is the same as eqn. 14 of Escobar and West 1994 Bayesian
%         % Density Estimation and Inference Using Mixtures
%         pia = (a+K_plus-1)/((a+K_plus-1)+(b-log(nu))*N)
%         if(rand < pia)
%             alpha = gamrnd(a+K_plus,b-log(nu))
%         else
%             alpha = gamrnd(a+K_plus-1,b-log(nu))
%         end
%     end
% 
%     if(METROPOLISALPHA)
%         % use a metropolis step to sample alpha
%         lp = lp_crp(class_id(:,sweep),alpha);
%         for(k=1:K_plus)
%             class_k_datapoint_indexes = find(class_id(:,sweep)==k);
%             %         lp= lp + sum(fvnlp(y(:,class_k_datapoint_indexes),phi{sweep}{k}.mean,phi{sweep}{k}.covariance));
%             lp= lp + sum(fvnlp(y(:,class_k_datapoint_indexes),mean_record{sweep}(:,k),covariance_record{sweep}(:,:,k)));
%             %         mu = phi{sweep}{k}.mean;
%             %         sigma = phi{sweep}{k}.covariance;
%             mu = mean_record{sweep}(:,k);
%             sigma = covariance_record{sweep}(:,:,k);
%             lp = lp + lpnormalinvwish(mu,sigma,mu_0,k_0,v_0,lambda_0);
%             lp = lp + -  gamlike([a_0 b_0],alpha);
%         end
% 
%         alpha_prop = alpha + randn*.1;
% 
%         if(alpha_prop < 0)
%             lp_alpha_prop = -Inf;
%         else
%             lp_alpha_prop = lp_crp(class_id(:,sweep),alpha_prop);
%             lp_alpha_prop = lp_alpha_prop -  gamlike([a_0 b_0],alpha_prop);
%         end
%         log_acceptance_ratio = lp_alpha_prop - lp;
%         if(log(rand)<min(log_acceptance_ratio,0))
%             alpha = alpha_prop;
%         end
%     end

    
    % record the current parameters values
    K_record(sweep) = K_plus; 
    alpha_record(sweep) = alpha;
    lP_record(sweep) = lp;
    
    if(GRAPHICS)

        figure(2),subplot(2,2,3),
        plot(K_record(1:sweep),'>-'); 
        xlabel('Iteration');ylabel('Number of clusters');
        figure(2),subplot(2,2,4),
        if D > 2
            scatter3(data(1,:),data(2,:),data(3,:),15,class_id(:,sweep),'o');
        else
            scatter(data(1,:),data(2,:),15,class_id(:,sweep),'o');
        end
        title('Semi-supervised Gibbs Sampling');
    end

end

