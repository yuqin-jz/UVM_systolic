CXX=/mnt/apps/public/COE/mg_apps/questa2025.1_1/questasim/gcc-10.3.0-linux_x86_64/bin/g++


CXXFLAGS = -MMD -MP -Wall -Wno-unused -Wno-unknown-pragmas \
           -std=c++11 \
           -DSC_INCLUDE_DYNAMIC_PROCESSES \
           -DSC_DISABLE_API_VERSION_CHECK \
           -fPIC          # <<< 关键：在编译阶段也打开 -fPIC

SO_NAME  = uvmc_min_sc.so

# 环境变量（你也可以在外部 export，再把这两行删掉）
#SYSTEMC_HOME ?= /mnt/coe/workspace/ece/ece720-common/tools/2024.10/matchlib_ex/systemc-2.3.3
UVMC_HOME    ?= /mnt/apps/public/COE/mg_apps/questa2025.1_1/questasim/uvmc-2.3.2
QUESTA_HOME  ?= /mnt/apps/public/COE/mg_apps/questa2025.1_1/questasim
#UVMC_SC_DIR = /mnt/apps/public/COE/mg_apps/questa2025.1_1/questasim/verilog_src/uvmc-2.3.2/src/connect/sc
UVMC_SC_DIR = /mnt/apps/public/COE/mg_apps/questa2025.1_1/questasim/uvmc-2.3.2/linux_x86_64
UVMC_LIBDIR = /mnt/apps/public/COE/mg_apps/questa2025.1_1/questasim/uvmc-2.3.2/linux_x86_64

OPTFLAGS = -O0 -g
CXXFLAGS += $(OPTFLAGS)

# 只编这个 SystemC+UVMC 文件进 .so
#SRC = systolica_uvmc_sc.cpp
SRC = sa_model_dpi.cpp
OBJ = $(SRC:.cpp=.o)

# 头文件路径
INCLUDES = -I. \
           -I$(SYSTEMC_HOME)/include \
           -I$(BOOST_HOME)/include \
           -I$(CATAPULT_HOME)/Mgc_home/shared/include \
           -I$(MATCHLIB_HOME)/cmod/include \
           -I$(QUESTA_HOME)/include \
           -I$(QUESTA_HOME)/verilog_src/uvmc-2.3.2/src/connect/sc

# 生成 .so 时用的库：只链 SystemC
LIBS_SO  = -L$(SYSTEMC_HOME)/lib-linux64 -lsystemc

REBUILDABLES = $(OBJ) $(SO_NAME)

all: $(SO_NAME)


$(SO_NAME): $(OBJ)
	$(CXX) $(CXXFLAGS) -shared $(OBJ) $(LIBS_SO) -o $@
	#$(CXX) $(CXXFLAGS) -shared $(OBJ) $(LIBS_SO) \
	#	-Wl,--whole-archive -L$(UVMC_LIBDIR) -luvmc_gcc103 -Wl,--no-whole-archive \
	#	-o $@
	@echo "Built shared lib $@ successfully"

-include $(OBJ:.o=.d)

%.d : %.cpp
	@$(CXX) -M $(CXXFLAGS) $(INCLUDES) $< > $@

%.o : %.cpp
	$(CXX) $(CXXFLAGS) $(INCLUDES) -o $@ -c $<

clean:
	-rm -f $(REBUILDABLES) *.d

