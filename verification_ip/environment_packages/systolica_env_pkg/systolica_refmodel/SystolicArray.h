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
#pragma once
#include <nvhls_connections.h>
#include <systemc.h>
#include "ProcessingElement.h"
#include <ac_reset_signal_is.h>
#include <ac_sysc_trace.h>
#include "typedef.h"
#include <ac_sysc_macros.h>
#include "Tieoff.h"

class SystolicArray : public sc_module {
 private:
  Connections::Combinational<DTYPE> inputConnection[N][N];
  Connections::Combinational<PE_DTYPE> psumConnection[N - 1][N];
  sc_signal<DTYPE> weightConnection[NROWS + 1][NCOLS];
  sc_signal<bool> weightValid;
  Connections::Combinational<ac_int<1,false>> swapConnection[NROWS * NCOLS -1];
  Connections::Combinational<ac_int<1, false> > finalswap;

 public:
  sc_in<bool> CCS_INIT_S1(clk);
  sc_in<bool> CCS_INIT_S1(reset_bar);

  Connections::In<DTYPE> arrayInput[N];
  Connections::In<ac_int<1,false>> arraySwap[N];
  Connections::In<Data1D<DTYPE, NCOLS> > CCS_INIT_S1(arrayWeight);
  Connections::In<PE_DTYPE> arrayPsum[N];
  Connections::Out<PE_DTYPE> arrayOutput[N];
  Connections::Out<bool> CCS_INIT_S1(weightSwapDone);

  //Connections::In CCS_INIT_S1(in_valid);
  //Connections::Out<bool> CCS_INIT_S1(out_valid);

  SC_CTOR(SystolicArray) {
    std::cout << "SystolicArray constructor: Instantiating array" << std::endl;
    PE *pe[N * N];
    for (int i = 0; i < NROWS; i++) {//row
      for (int j = 0; j < NCOLS; j++) {//col
        pe[i * NCOLS + j] = new PE( sc_gen_unique_name("pe_inst"));
        pe[i * NCOLS + j]->clk(clk);
        pe[i * NCOLS + j]->reset_bar(reset_bar);

        if (j == 0) {
          pe[i * NCOLS + j]->inputIn(arrayInput[i]);
        } else {
          pe[i * NCOLS + j]->inputIn(inputConnection[i][j - 1]);
        }

        pe[i * NCOLS + j]->weightIn(weightConnection[i][j]);
        pe[i * NCOLS + j]->weightValid(weightValid);

	if (i == 0) {
          pe[i * NCOLS + j]->psumIn(arrayPsum[j]);
        } else {
          pe[i * NCOLS + j]->psumIn(psumConnection[i - 1][j]);
        }
        if (j == 0) {
          pe[i * NCOLS + j]->swapIn(arraySwap[i]);
        } else {
          pe[i * NCOLS + j]->swapIn(swapConnection[i * NCOLS + j - 1]);
        }

        if (i == NROWS - 1 && j == NCOLS - 1) {
          pe[i * NCOLS + j]->swapOut(finalswap);
        } else {
          pe[i * NCOLS + j]->swapOut(swapConnection[i * NCOLS + j]);
        }

        pe[i * NCOLS + j]->inputOut(inputConnection[i][j]);
        pe[i * NCOLS + j]->weightOut(weightConnection[i + 1][j]);
        if (i == NROWS - 1) {
          pe[i * NCOLS + j]->psumOut(arrayOutput[j]);
        } else {
          pe[i * NCOLS + j]->psumOut(psumConnection[i][j]);
        }
      }
    }

    SC_THREAD(sendWeights);
    sensitive << clk.pos();
    NVHLS_NEG_RESET_SIGNAL_IS(reset_bar);
    SC_THREAD(checkSwapDone);
    sensitive << clk.pos();
    NVHLS_NEG_RESET_SIGNAL_IS(reset_bar);

    // Tie off unused Connections
    Tieoff<DTYPE> *inputConnectionTieoff[NROWS];
    for (int i = 0; i < NROWS; i++) {
      inputConnectionTieoff[i] =
          new Tieoff<DTYPE>(sc_gen_unique_name("i_tieoff"));
      inputConnectionTieoff[i]->in(inputConnection[i][NCOLS - 1]);
    }

    Tieoff<ac_int<1, false> > *weightSwapTieoff[NROWS - 1];
    for (int i = 0; i < NROWS - 1; i++) {
      weightSwapTieoff[i] =
          new Tieoff<ac_int<1, false> >(sc_gen_unique_name("s_tieoff"));
      weightSwapTieoff[i]->in(swapConnection[i * NCOLS + NCOLS - 1]);
    }
  }
  void sendWeights() {
    for (int j = 0; j < NCOLS; j++) {
      weightConnection[0][j].write(DTYPE());
    }
    weightValid.write(false);
    arrayWeight.Reset();
    //cout<<sc_core::sc_time_stamp()<<" "<<name()<<" 2-1. sendWeights initialization"<<endl;

    wait();

#pragma hls_pipeline_init_interval 1
#pragma hls_pipeline_stall_mode flush
    while (true) {
      Data1D<DTYPE, NCOLS> arrayWeights;
      if (arrayWeight.PopNB(arrayWeights)) {
        weightValid.write(true);

      } else {
        weightValid.write(false);
      }

#pragma hls_unroll yes
      for (int i = 0; i < NCOLS; i++) {
        weightConnection[0][i].write(arrayWeights[i]);
      }

      wait();
    }
  }

  void checkSwapDone() {
    finalswap.ResetRead();
    weightSwapDone.Reset();
    bool temp;
    //cout<<sc_core::sc_time_stamp()<<" "<<name()<<" 2-2. checkSwapDone initialization"<<endl;
    wait();
#pragma hls_pipeline_init_interval 1
#pragma hls_pipeline_stall_mode flush
    while (true) {
      ac_int<1, false> swap = finalswap.Pop();
      //cout<<name()<<" finalswap "<<swap<<endl;
      if (swap) {
        temp=true;
        weightSwapDone.Push(temp);
      }
      wait();
    }
  }
};

