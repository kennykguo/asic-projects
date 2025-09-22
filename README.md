# Caravel User Project

[![License](https://img.shields.io/badge/License-Apache%202.0-blue.svg)](https://opensource.org/licenses/Apache-2.0) [![UPRJ_CI](https://github.com/efabless/caravel_project_example/actions/workflows/user_project_ci.yml/badge.svg)](https://github.com/efabless/caravel_project_example/actions/workflows/user_project_ci.yml) [![Caravel Build](https://github.com/efabless/caravel_project_example/actions/workflows/caravel_build.yml/badge.svg)](https://github.com/efabless/caravel_project_example/actions/workflows/caravel_build.yml)

| :exclamation: Important Note            |
|-----------------------------------------|

## Please fill in your project documentation in this README.md file 

Refer to [README](docs/source/index.md) for this sample project documentation.

# Testing
### test the sample counter design
make user_proj_example

### test the user project wrapper
make user_project_wrapper

### run rtl simulation
make verify-io_ports-rtl

### check for successful completion
echo "Installation successful if no errors above"


## OpenLane testing
### enter openlane environment
cd ~/asic_projects
make mount

### inside the docker container, test a design
./flow.tcl -design spm -tag test

### exit container
exit


## Hardening design
make <design_name>


## Integrate with user wrapper
cd ~/asic_projects
### modify verilog/rtl/user_project_wrapper.v
### update openlane/user_project_wrapper/config.tcl

### harden the complete wrapper
make user_project_wrapper




# Run verification
cd ~/asic_projects
### rtl simulation
make verify-<testbench-name>-rtl

### gate level simulation  
make verify-<testbench-name>-gl

### run precheck
make precheck
make run-precheck
