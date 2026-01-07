// Copyright 2022 The Google Research Authors.
//
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.
// You may obtain a copy of the License at
//
//     http://www.apache.org/licenses/LICENSE-2.0
//
// Unless required by applicable law or agreed to in writing, software
// distributed under the License is distributed on an "AS IS" BASIS,
// WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
// See the License for the specific language governing permissions and
// limitations under the License.
//
// -----------------------------------------------------------------------------
// Modifications and extensions Copyright 2025 <Yuqin Wang>
//
// This file has been modified for a take-home interview assignment
// to develop and extend the verification environment.
#include <tlm.h>
#include <iostream>
#include <vector>          //
#include <deque>
#include <queue>
#include "svdpi.h"
#define SC_INCLUDE_DYNAMIC_PROCESSES
#define SC_DISABLE_API_VERSION_CHECK
#include <nvhls_module.h>
#include <ac_reset_signal_is.h>
#include <systemc>
#include <nvhls_connections.h>
#include "typedef.h"
#include <ac_sysc_macros.h>
#include <ac_sysc_trace.h>
#include "SystolicArray.h"
#include "Skewer.h"


using namespace sc_core;
using namespace std;

// for store vector<vector<int>> in fifo : print + dump
namespace sc_core {
    template<>
    inline void sc_fifo<std::vector<std::vector<int>>>::print(std::ostream& os) const
    {
        int n = num_available();
        os << "sc_fifo<vector<vector<int>>> (num_available=" << n << ")";
    }
    
    template<>
    inline void sc_fifo<std::vector<std::vector<int>>>::dump(std::ostream& os) const
    {
        int n = num_available();
        os << "sc_fifo<vector<vector<int>>> dump, num_available=" << n << std::endl;
        // stop printing m_buf[i]，avoid os << m_buf[i] , trigger operator<<
    }
} 

// UVM transaction
struct sv_seq_item {
    int M;
    int delay;
};
inline std::ostream& operator<<(std::ostream& os, const sv_seq_item& v) {
    os << "{M=" << v.M << ", delay=" << v.delay << "}";
    return os;
}

//global FIFO：DPI write, SystemC read
sc_core::sc_fifo<std::vector<std::vector<int>>> A_fifo("A_fifo", 16);
sc_core::sc_fifo<std::vector<std::vector<int>>> B_fifo("B_fifo", 16);
sc_core::sc_fifo<std::vector<std::vector<int>>> C_fifo("C_fifo", 16);
//std::queue <std::vector<std::vector<int>>> C_queue;
std::vector <sv_seq_item> M_queue;
//DnnAccelerator
class DnnAccelerator : public sc_module {
 private:
  //systolicarray
  Connections::Combinational<DTYPE> arrayInput[NROWS];
  Connections::Combinational<Data1D<DTYPE, NCOLS>> arrayWeight;

  Connections::Combinational<PE_DTYPE> arrayOutput[NCOLS];
  Connections::Combinational<PE_DTYPE> arrayPsum[NCOLS];
  Connections::Combinational<ac_int<1,false>> arraySwap[NROWS];
  //Skewer
  Connections::Combinational<Data1D<DTYPE, NROWS>> CCS_INIT_S1(inputSkewerDin);
  Connections::Combinational<Data1D<ac_int<1,false>, NROWS,0>> CCS_INIT_S1(swapSkewerDin);
  Connections::Combinational<Data1D<PE_DTYPE, NCOLS>> CCS_INIT_S1(psumOutSkewerDout);
  Connections::Combinational<Data1D<PE_DTYPE, NCOLS>> CCS_INIT_S1(psumInSkewerDin);

  Connections::Combinational<bool> CCS_INIT_S1(weightLoadDone);
  Connections::Combinational<bool> CCS_INIT_S1(weightSwapDone);

  SerializedSkewer<DTYPE, NROWS> CCS_INIT_S1(inputSkewer);
  SerializedSkewer<ac_int<1,false>, NROWS,0> CCS_INIT_S1(swapSkewer);
  SerializedSkewer<PE_DTYPE, NCOLS> CCS_INIT_S1(psumInSkewer);
  DeserializedSkewer<PE_DTYPE, NCOLS> CCS_INIT_S1(psumOutSkewer);
  int weight_blk_cnt=0;
  int input_blk_cnt=0;
  int output_blk_cnt=0;
  SystolicArray CCS_INIT_S1(systolica);
 public:
  static const int kDebugLevel = 0;
  sc_in<bool> CCS_INIT_S1(clk);
  sc_in<bool> CCS_INIT_S1(reset_bar);

  //Connections::Out<bool> doneOut;

  SC_CTOR(DnnAccelerator) {
  std::cout <<name()<< " DnnAccelerator constructor " << std::endl;
    systolica.clk(clk);
    systolica.reset_bar(reset_bar);
    for (int i = 0; i < NROWS; i++) {
      systolica.arrayInput[i](arrayInput[i]);
      systolica.arraySwap[i](arraySwap[i]);
    }
    systolica.arrayWeight(arrayWeight);
    for (int i = 0; i < NCOLS; i++) {
      systolica.arrayPsum[i](arrayPsum[i]);
      systolica.arrayOutput[i](arrayOutput[i]);
    }
    systolica.weightSwapDone(weightSwapDone);

    inputSkewer.clk(clk);
    inputSkewer.reset_bar(reset_bar);
    inputSkewer.din(inputSkewerDin);
    for (int i = 0; i < NROWS; i++) {
      inputSkewer.dout[i](arrayInput[i]);
    }

    swapSkewer.clk(clk);
    swapSkewer.reset_bar(reset_bar);
    swapSkewer.din(swapSkewerDin);
    for (int i = 0; i < NROWS; i++) {
      swapSkewer.dout[i](arraySwap[i]);
    }

    psumInSkewer.clk(clk);
    psumInSkewer.reset_bar(reset_bar);
    psumInSkewer.din(psumInSkewerDin);
    for (int i = 0; i < NROWS; i++) {
      psumInSkewer.dout[i](arrayPsum[i]);
    }

    psumOutSkewer.clk(clk);
    psumOutSkewer.reset_bar(reset_bar);
    for (int i = 0; i < NCOLS; i++) {
      psumOutSkewer.din[i](arrayOutput[i]);
    }
    psumOutSkewer.dout(psumOutSkewerDout);

    SC_THREAD(process_weights);
    sensitive << clk.pos();
    async_reset_signal_is(reset_bar, false);

    SC_THREAD(process_input_psum);
    sensitive << clk.pos();
    async_reset_signal_is(reset_bar, false);
    //set_stack_size(SC_DEFAULT_STACK_SIZE * 256);
  }

  void process_weights() {
    arrayWeight.ResetWrite();
    weightSwapDone.ResetRead();
    weightLoadDone.ResetWrite();
    bool temp;
    int fold_num;
    svDATA_BLK Bweight;
    cout<<sc_core::sc_time_stamp()<<" "<<name()<<" 2-1. process_weights initialization"<<endl;
    wait();
    while (true) {
      if(B_fifo.nb_read(Bweight)){
        cout<<sc_core::sc_time_stamp()<<" "<<name()<<" B_fifo.size="<<B_fifo.num_available()<<endl;
	if(M_queue.size()<=weight_blk_cnt){
	    fold_num=1;
	    cout<<sc_core::sc_time_stamp()<<" "<<name()<<" M_queue.size="<<M_queue.size()<<endl;
	}else fold_num= (M_queue[weight_blk_cnt].M % NROWS == 0) ? (M_queue[weight_blk_cnt].M / NROWS) : (M_queue[weight_blk_cnt].M / NROWS + 1);
        for (int k = 0; k < fold_num; k++) {
          for (int j = NROWS-1; j >=0 ; j--) {
            Data1D<DTYPE, NCOLS> weights;
#pragma hls_pipeline_init_interval 1
            for (int i = 0; i < NCOLS; i++) {
	        if(k*NROWS+j<Bweight.size())
	            weights.value[i] = Bweight[k*NROWS+j][i];
		else 
	            weights.value[i] = 0;
	    }
	    arrayWeight.Push(weights);
	    CDCOUT(sc_time_stamp() << " " << name() <<" k: "<<k<<" j: "<<j<< " WeightsChannel= "
	    << weights<<endl, kDebugLevel);
	  }
	  weightLoadDone.Push(temp);
	  temp = weightSwapDone.Pop();
	}
	weight_blk_cnt++;
      }
      wait();
      // wait for swap to propagate throughout the entire array before filling
    }
  }
  //DATA_BLK convert_BLK( std::vector<std::vector<int>> input_BLK){
  //      for(int i=0; i<input_BLK.size();i++){
  //          for(int j=0; j<input_BLK[0].size();j++){
  //      }
  //}

  void process_input_psum() {
    inputSkewerDin.ResetWrite();
    psumInSkewerDin.ResetWrite();
    psumOutSkewerDout.ResetRead();
    swapSkewerDin.ResetWrite();
    weightLoadDone.ResetRead();
    //TODOdoneOut.Reset();
    svDATA_BLK Coutput;
    svDATA_BLK Ainput;
    int accum_waddr=0; 
    int psumOut_cnt=0; 
    int fold_num;
    int avil_accum=0;
    std::deque<int> fold_fifo;
    cout<<sc_core::sc_time_stamp()<<" "<<name()<<" 2-2. run initialization"<<endl;
    wait();
    while (true) {
      wait();
      Data1D<PE_DTYPE, NCOLS> accumulation_buffer[NROWS];
      if(A_fifo.nb_read(Ainput)){
        CDCOUT(sc_time_stamp()<<" "<<name()<<" A_fifo nont empty "<<A_fifo.num_available()<<endl,kDebugLevel);
	if(M_queue.size()<=input_blk_cnt){
	    fold_num=1;
	    cout<<sc_core::sc_time_stamp()<<" "<<name()<<" M_queue.size="<<M_queue.size()<<endl;
	}else fold_num= (M_queue[input_blk_cnt].M % NROWS == 0) ? (M_queue[input_blk_cnt].M / NROWS) : (M_queue[input_blk_cnt].M / NROWS + 1);
	fold_fifo.push_back(fold_num);
	avil_accum=0;
        for (int k = 0; k < fold_num; k++) {
          bool temp = weightLoadDone.Pop();
          for (int j = 0; j < NCOLS ; j++) {
            Data1D<DTYPE, NCOLS> outputs;
            Data1D<PE_DTYPE, NCOLS> results;
            if(psumOutSkewerDout.PopNB(results)) {
                if (psumOut_cnt==(fold_fifo.front()-1)) {
                  outputs = saturation(results);
        	  std::vector<int> row_inC;
        	  for (int i = 0; i < NROWS; i++) {
        		row_inC.push_back(int(outputs.value[i]));
        	  }
        	  Coutput.push_back(row_inC);
        	  if(Coutput.size()==NCOLS){
        		C_fifo.write(Coutput);
        		Coutput.clear();
        	  }
                  CDCOUT(sc_time_stamp() << " " << name() << " k,j " <<k<<' ' <<j<<"  outputs = "<<outputs<<endl, kDebugLevel);
                } else {
                  accumulation_buffer[accum_waddr] = results;
		  avil_accum++;
                  CDCOUT(sc_time_stamp() << " " << name() << " k,j " <<k<<' ' <<j<<" accumulation_buffer["<<accum_waddr<<"]= "<<accumulation_buffer[accum_waddr]<<" psumOut_cnt= "<<psumOut_cnt<<endl, kDebugLevel);
                }
                if(accum_waddr==NROWS-1){
                    accum_waddr=0;
		    if(psumOut_cnt==(fold_fifo.front()-1)){
			psumOut_cnt=0;
			fold_fifo.pop_front();
		    }else psumOut_cnt++;
        	}else
                    accum_waddr++;
            }//pop available psum/output
	    int num_psum=0;
	    int popnb=0;
	    //num_psum=(k==0)?0:j-accum_waddr;
	    if(k==0|| (j<accum_waddr)){
	      num_psum=0;
	    }else{
	 	//if(j==0 && accum_waddr==0 && avil_accum==0) num_psum=1;
	        //else num_psum=j-accum_waddr+1;
	        num_psum=j-accum_waddr+1;
	    }
	    CDCOUT(sc_time_stamp() << " " << name() << " k,j " <<k<<' ' <<j<<" fold_num="<<fold_fifo.front()<<" psumOut_cnt= "<<psumOut_cnt<<" num_psum="<<num_psum<<" j-accum_waddr="<<j-accum_waddr<<" popnb"<<popnb<<endl, kDebugLevel);
            for(int a=0;a<num_psum;a++) {
		    results=psumOutSkewerDout.Pop();
                // Write to accumulation buffer or to output channel if
                 // CDCOUT(sc_time_stamp() << " " << name() << " k,j " <<k<<' ' <<j<<" fold_num="<<fold_fifo.front()<<" psumOut_cnt= "<<psumOut_cnt" num_psum="<<num_psum<<endl, kDebugLevel);
                if (psumOut_cnt==(fold_fifo.front()-1)) {
                  outputs = saturation(results);
        	  std::vector<int> row_inC;
        	  for (int i = 0; i < NROWS; i++) {
        		row_inC.push_back(int(outputs.value[i]));
        	  }
        	  Coutput.push_back(row_inC);
        	  if(Coutput.size()==NCOLS){
        		C_fifo.write(Coutput);
        		Coutput.clear();
        	  }
                  CDCOUT(sc_time_stamp() << " " << name() << " k,j " <<k<<' ' <<j<<"  outputs = "<<outputs<<endl, kDebugLevel);
                } else {
                  accumulation_buffer[accum_waddr] = results;
		  avil_accum++;
                  CDCOUT(sc_time_stamp() << " " << name() << " k,j " <<k<<' ' <<j<<" accumulation_buffer["<<accum_waddr<<"]= "<<accumulation_buffer[accum_waddr]<<" psumOut_cnt= "<<psumOut_cnt<<endl, kDebugLevel);
                }
                if(accum_waddr==NROWS-1){
                    accum_waddr=0;
		    if(psumOut_cnt==(fold_fifo.front()-1)){
			psumOut_cnt=0;
			fold_fifo.pop_front();
		    }else psumOut_cnt++;
        	}else
                    accum_waddr++;
            }//pop available psum/output
//////////////////
            Data1D<DTYPE, NROWS> inputs;
            Data1D<ac_int<1,false>, NROWS,0> swaps;
            Data1D<PE_DTYPE, NCOLS> psum;
            if(k!=0){
              psum = accumulation_buffer[j];
	      avil_accum--;
            }
            else{
                for (int i = 0; i < NCOLS; i++) {
                  psum.value[i] = 0;
                }
            }
            psumInSkewerDin.Push(psum);
	    CDCOUT(sc_time_stamp() << " " << name() << "psumsChannel= "<<psum<<endl, kDebugLevel);
#pragma pipeline_init_interval 1
            for (int i = 0; i < NROWS; i++) {
        	if(j==0)
        	  swaps.value[i]=1;
        	else
        	  swaps.value[i]=0;
                if((k*NROWS+i)>=Ainput[0].size()){
                  inputs.value[i] =  0;
		  CDCOUT(sc_time_stamp() << " " << name() << "k,j,i="<<k<<j<<i<<" inputs.value["<<i<<"]= "<<inputs.value[i]<<" 1 "<<' '<<Ainput[0].size()<<endl, kDebugLevel);
        	}else{
                  inputs.value[i] =  Ainput[j][k*NROWS+ i];
		  CDCOUT(sc_time_stamp() << " " << name() << "k,j,i="<<k<<j<<i<<" inputs.value["<<i<<"]= "<<inputs.value[i]<<" 2 "<<' '<<Ainput[0].size()<<endl, kDebugLevel);
		}
            }
            inputSkewerDin.Push(inputs);
            swapSkewerDin.Push(swaps);
            CDCOUT(sc_time_stamp() << " " << name() << " k,j "
            <<k<<' ' <<j<<" inputsChannel= "<<inputs
            << endl, 0);
          }//j
	}//k
	input_blk_cnt++;
      }//empty
      Data1D<DTYPE, NCOLS> outputs; 
      Data1D<PE_DTYPE, NCOLS> results;
      if (psumOutSkewerDout.PopNB(results)) {
          accumulation_buffer[accum_waddr] = results;
	  avil_accum++;
	  CDCOUT(sc_time_stamp() << " " << name() << " flush output at accumulation_buffer[" <<accum_waddr<<"] = "<<outputs<<endl, kDebugLevel);
          if(accum_waddr==NROWS-1){
              accum_waddr=0;
	      if(psumOut_cnt==(fold_fifo.front()-1)){
	  	psumOut_cnt=0;
	  	fold_fifo.pop_front();
	      }else psumOut_cnt++;
          }else
              accum_waddr++;
          wait();
      }
      //doneOut.Push(done_flg);
    }//while(true)
  }

    Data1D<DTYPE, NCOLS> saturation(Data1D<PE_DTYPE, NCOLS> results){
      Data1D<DTYPE, NCOLS> outputs;
      for(int i=0;i<NCOLS;i++){
        outputs[i] = (results[i] > POS_DTYPE_OVERFLOW) ? POS_DTYPE_OVERFLOW :
                     (results[i] < NEG_DTYPE_OVERFLOW) ? NEG_DTYPE_OVERFLOW :
                     (DTYPE)results[i];

      }
     return outputs;
   }

};

class SC_top : public sc_module {
 public:
   DnnAccelerator dnn;
   sc_clock clk;
    sc_signal<bool> CCS_INIT_S1(reset_bar);

    SC_HAS_PROCESS(SC_top);

    SC_top(sc_module_name name)
        : sc_module(name)
        , dnn("dnn")
        , clk("clk", 20.0, SC_NS, 0.5, 0, SC_NS, true)
   {

     dnn.clk(clk);
     dnn.reset_bar(reset_bar);
	std::cout << "[SystemC] SC_top constructor" << std::endl;
        SC_THREAD(consumer1);
        //SC_THREAD(consumer2);
	//sensitive << clk.pos();
	//async_reset_signal_is(reset_bar, false);
        //SC_THREAD(consumer3);
    }

    void consumer1() {
     reset_bar = 1;
     wait(2, SC_NS);
     reset_bar = 0;
     wait(2, SC_NS);
     reset_bar = 1;

    cout<<sc_core::sc_time_stamp()<<" "<<name()<<" run end"<<clk<<endl;

    while (1) {
      wait();
    }

    }
};

SC_top g_seqfifo("g_seqfifo");

extern "C" void dpi_hello(double ns)
{
    static bool first = true;
    if (first) {
        first = false;
        std::cout << "[SystemC] kernel started by dpi_hello()" << std::endl;
    }

    sc_core::sc_start(sc_core::sc_time(ns, sc_core::SC_NS));
}


extern "C" void sa_model_item(int M, int delay) {
    std::cout << "[DPI] got seq_item: M=" << M
              << " delay=" << delay << std::endl;

    sv_seq_item temp;
    temp.M = M;
    temp.delay = delay;
    M_queue.push_back(temp);
    std::cout << "[DPI] write sequence item " << M << std::endl;
}
static int get_int_2d(const svOpenArrayHandle h, int row, int col) {
    void* p = svGetArrElemPtr2(h, row, col);
    return *static_cast<int*>(p);
}

// DPI 
extern "C" void sa_model_AB_int(
    int rows,
    int cols,
    const svOpenArrayHandle A_h,
    const svOpenArrayHandle B_h,int M, int delay)
{
    std::cout << "[DPI] sa_model_AB_int rows=" << rows
              << " cols=" << cols << std::endl;

    std::vector<std::vector<int>> itemA(rows,std::vector<int>(cols,0));
    std::vector<std::vector<int>> itemB(cols,std::vector<int>(rows,0));

    for (int r = 0; r < rows; ++r) {
        for (int c = 0; c < cols; ++c) {
            itemA[r][c] = get_int_2d(A_h, r, c);
            itemB[c][r] = get_int_2d(B_h, c, r);
        }
    }
    sv_seq_item temp;
    temp.M = M;
    temp.delay = delay;
    M_queue.push_back(temp);
    std::cout << "[SystemC] A_fifo write row"<<rows<<" col"<<cols<< std::endl;
    A_fifo.write(itemA);
    B_fifo.write(itemB);
    std::cout << "[SystemC] B_fifo write" <<"B_fifo.size="<<B_fifo.num_available()<< std::endl;
}

int sc_main(int argc, char* argv[]) {
    std::cout << "[SystemC] sc_main start" << std::endl;
    return 0;
}

