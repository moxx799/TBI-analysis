function [hist_assignments, Ls, Ks, sampled_mixtures] = ...
    constrained_dpmix_infer(X,X_ind,trainSP_ind,ML,CL, options)



[N, D] = size(X);
num_iters = 100;

% Default model options.
isSamplingDPparameter = 0;
prior_r = 1;
prior_alpha = 1;

if isfield( options, 'n_components' )
    n_components = options.n_components;
end
if isfield( options, 'num_iters' )
    num_iters = options.num_iters;
end
if isfield( options, 'prior_r' )
    prior_r = options.prior_r;
end
if isfield( options, 'prior_alpha' )
    prior_alpha = options.prior_alpha;
end
if isfield( options, 'isSamplingDPparameter' )
    isSamplingDPparameter = options.isSamplingDPparameter ;
end

% Set priors for Gaussian-Wishart
prior.r = prior_r;
prior.nu = D;
prior.S = options.prior_S; % 0.05*eye(D);
prior.m = zeros(1,D);% mean(X);%% 
prior.Chol = cholcov(prior.S);
% Dirichlet prior (for component weights)
prior.alpha = prior_alpha;
% Dirichlet parameter prior(beta prior paramters for alpha)
prior.a = 1;
prior.b = 1;


% table initialization !!!
assignments = zeros(N,n_components);   
% initialize assigments with kmeans
% cidx = kmeans(X,n_components,'emptyaction','singleton');
% for z = 1:n_components
%     assignments(cidx==z,z) = 1;
% end
% randome initialization
% table_id = ceil(n_components*rand(N,1));
% for n = 1:N
%    assignments(n,table_id(n)) = 1;
% end
table_id = ceil(n_components*rand(size(ML,1),1));
for g = 1:size(ML,1) % for each linked group
    for t = 1:length(ML{g})
        assignments(ML{g}(t),table_id(g)) = 1;
    end
end
for c = 1:size(trainSP_ind,1)
    for t = 1:length(trainSP_ind{c})
        ct_ind = find(X_ind == trainSP_ind{c}(t));        
        assignments( ct_ind, :) = zeros(length(ct_ind), n_components);
        assignments( ct_ind, c) = 1;
    end
end
% for test use only
% cluster_labels = zeros(size(X,1),1);
% for j = 1:length(cluster_labels)
%     cluster_labels(j) = find(assignments(j,:)==1);
% end



% initialize posteriors
post.ns = NaN(n_components,1);
post.rs = NaN(n_components,1);
post.nus = NaN(n_components,1);
post.ms = NaN(n_components,D);
post.Chols = NaN(D,D,n_components);
post.alphas = NaN(n_components,1);  %%% no use???

global gammaterm_n;
gammaterm_n = NaN(N,1);


% Main inference loop
for i = 1:num_iters
    disp(['Iteration ' num2str(i) '/' num2str(num_iters) ':' ' num_cluster = ' num2str(size(assignments,2))])

    % Calculate posteriors for Gaussian-Wishart hyper-parameters.
    % (integrate out means and covariances of latent Gaussians, exactly).
    for z = 1:n_components
        post.ns(z) = sum(assignments(:,z),1);
        post.alphas(z) = prior.alpha + post.ns(z);
        post.rs(z) = prior.r + post.ns(z);
        post.nus(z) = prior.nu + post.ns(z);
        if post.ns(z) > 0
            Xz = X(assignments(:,z)==1,:);
            post.ms(z,:) = (prior.r*prior.m+sum(Xz,1))/(prior.r+post.ns(z));
            S = prior.S+Xz'*Xz+prior.r*(prior.m'*prior.m)-post.rs(z)*(post.ms(z,:)'*post.ms(z,:));
            post.Chols(:,:,z) = cholcov(S);
        else
            % Store covariances in Cholesky form.
            post.ms(z,:) = prior.m;
            post.Chols(:,:,z) = cholcov(prior.S);
        end
    end

    % Sampling cluster assignments conditioned on x locations.
    % if strcmp(options.constraints,'ON')
    [L,assignments,post] = constrained_dpmix_gibbs(X,ML,CL,assignments,prior,post);
	%[L,assignments,post] = gaussian_dpmixture_gibbsstep(X,assignments,prior,post);

    

    n_components = size(assignments,2);
    hist_assignments{i} = assignments;
    Ls(i) = L;
    Ks(i) = n_components;
    % save normal-Wishart posteriors and GPLVM parameters
    sampled_mixtures(i) = post;   
    
    % update alpha
    if isSamplingDPparameter == 1
        prior.alpha = sampling_dphyperparameter(prior.alpha,N,n_components, prior.a,prior.b);
    end 
        
end

end
