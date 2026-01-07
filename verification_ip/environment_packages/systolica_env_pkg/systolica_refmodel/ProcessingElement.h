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
#include <systemc.h>
#include <nvhls_connections.h>
#include "typedef.h"
#include <ac_reset_signal_is.h>
#include <ac_sysc_trace.h>
#include "typedef.h"
#include <ac_sysc_macros.h>

class PE : public sc_module {
 private:
  sc_signal<DTYPE> updatedWeight;
  DTYPE weight_use;
  DTYPE weightFifo;
  bool rd_weight_ptr=false;
  bool wr_weight_ptr=false;

 public:
  static const int kDebugLevel = 0;
  sc_in<bool> CCS_INIT_S1(clk);
  sc_in<bool> CCS_INIT_S1(reset_bar);

  sc_in<DTYPE> CCS_INIT_S1(weightIn);
  sc_in<bool> CCS_INIT_S1(weightValid);
  sc_out<DTYPE> CCS_INIT_S1(weightOut);


  Connections::In<DTYPE> CCS_INIT_S1(inputIn);
  Connections::In<PE_DTYPE> CCS_INIT_S1(psumIn);
  Connections::In<ac_int<1,false>> CCS_INIT_S1(swapIn);

  Connections::Out<DTYPE> CCS_INIT_S1(inputOut);
  Connections::Out<PE_DTYPE> CCS_INIT_S1(psumOut);
  Connections::Out<ac_int<1,false>> CCS_INIT_S1(swapOut);

  SC_CTOR(PE) {
    updatedWeight.write(0);
    SC_THREAD(preloadWeight);
    sensitive << clk.pos();
    NVHLS_NEG_RESET_SIGNAL_IS(reset_bar);

    SC_THREAD(run);
    sensitive << clk.pos();
    NVHLS_NEG_RESET_SIGNAL_IS(reset_bar);

  }

  void preloadWeight() {
    weightOut.write(DTYPE());
    wait();
    while (true) {
      if (weightValid.read()) {
        weightFifo = weightIn.read();
        updatedWeight = weightFifo;
        cout<<name()<<" new weight = "<<updatedWeight<<endl;
      }
      weightOut.write(weightFifo);
      wait();
    }
  }

  void run() {
    inputIn.Reset();
    inputOut.Reset();
    psumIn.Reset();
    psumOut.Reset();
    swapIn.Reset();
    swapOut.Reset();
    wait();
    while (true) {
      DTYPE input = inputIn.Pop();
      DTYPE psum = psumIn.Pop();
      ac_int<1,false> swap = swapIn.Pop();
      CDCOUT(sc_time_stamp() << " " << name() << "swap="<<swap<<" weight_use="<<weight_use<<endl, kDebugLevel);
      if (swap) {
	weight_use=updatedWeight;
      }
      PE_DTYPE output = mac(input, weight_use, psum);
      CDCOUT(sc_time_stamp() << " " << name() << " "
          << input << " * " << weight_use << " + " << psum <<" = "
          << output 
          << endl, kDebugLevel);
      inputOut.Push(input);
      psumOut.Push(output);
      swapOut.Push(swap);
      wait();
    }
  }

 PE_DTYPE mac(PE_DTYPE input, PE_DTYPE weight, PE_DTYPE psum) {
     PE_DTYPE result = (PE_DTYPE)input * (PE_DTYPE)weight + (PE_DTYPE)psum;

     return result;
 }

};

