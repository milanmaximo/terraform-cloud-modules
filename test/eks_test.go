package test

import (
	"testing"
	"time"

	"github.com/gruntwork-io/terratest/modules/aws"
	"github.com/gruntwork-io/terratest/modules/terraform"
	"github.com/stretchr/testify/assert"
)

func TestEKSModule(t *testing.T) {
	t.Parallel()

	awsRegion := "us-east-1"
	clusterName := "test-eks-cluster"

	vpcTerraformOptions := &terraform.Options{
		TerraformDir: "../aws/vpc",
		Vars: map[string]interface{}{
			"vpc_name":             clusterName + "-vpc",
			"vpc_cidr":             "10.0.0.0/16",
			"availability_zones":   []string{"us-east-1a", "us-east-1b"},
			"public_subnet_cidrs":  []string{"10.0.1.0/24", "10.0.2.0/24"},
			"private_subnet_cidrs": []string{"10.0.10.0/24", "10.0.11.0/24"},
		},
	}

	defer terraform.Destroy(t, vpcTerraformOptions)
	terraform.InitAndApply(t, vpcTerraformOptions)

	vpcID := terraform.Output(t, vpcTerraformOptions, "vpc_id")
	publicSubnetIDs := terraform.OutputList(t, vpcTerraformOptions, "public_subnet_ids")
	privateSubnetIDs := terraform.OutputList(t, vpcTerraformOptions, "private_subnet_ids")

	eksTerraformOptions := terraform.WithDefaultRetryableErrors(t, &terraform.Options{
		TerraformDir: "../aws/eks",
		Vars: map[string]interface{}{
			"cluster_name":         clusterName,
			"cluster_version":      "1.29",
			"vpc_id":               vpcID,
			"public_subnet_ids":    publicSubnetIDs,
			"private_subnet_ids":   privateSubnetIDs,
			"enable_irsa":          true,
		},
	})

	defer terraform.Destroy(t, eksTerraformOptions)
	terraform.InitAndApply(t, eksTerraformOptions)

	clusterID := terraform.Output(t, eksTerraformOptions, "cluster_id")
	assert.Equal(t, clusterName, clusterID)

	cluster := aws.GetEksCluster(t, awsRegion, clusterName)
	assert.Equal(t, "ACTIVE", *cluster.Status)
	assert.Equal(t, "1.29", *cluster.Version)

	// Wait for cluster to be fully ready
	time.Sleep(2 * time.Minute)

	oidcIssuerURL := terraform.Output(t, eksTerraformOptions, "cluster_oidc_issuer_url")
	assert.NotEmpty(t, oidcIssuerURL)
}
