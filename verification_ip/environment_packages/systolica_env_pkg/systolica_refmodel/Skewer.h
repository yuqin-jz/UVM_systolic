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
#ifndef SKEWER_H_
#define SKEWER_H_

#include <nvhls_connections.h>
#include <systemc.h>
#include "typedef.h"

#include <boost/preprocessor/stringize.hpp>
#include <boost/preprocessor/repetition/repeat.hpp>
//#include "boost1830/boost/preprocessor/stringize.hpp"
//#include "boost1830/boost/preprocessor/repetition/repeat.hpp"


#define REPEAT(x) BOOST_PP_REPEAT(DIMENSION, x, 0)

template <typename TTYPE, int SIZE,bool en=1>
class SerializedSkewer : public sc_module {
 private:
#define DECL_FIFOS(z, i, unused) sc_fifo<TTYPE> BOOST_PP_CAT(fifo, i);
  REPEAT(DECL_FIFOS)
  int dummy;

 public:
  sc_in<bool> CCS_INIT_S1(clk);
  sc_in<bool> CCS_INIT_S1(reset_bar);

  Connections::In<Data1D<TTYPE, SIZE,en> > CCS_INIT_S1(din);
  Connections::Out<TTYPE> dout[SIZE];

#define FIFO_SIZE_INIT(z, i, unused) BOOST_PP_CAT(fifo, i)(i + 2),

  SC_CTOR(SerializedSkewer) : REPEAT(FIFO_SIZE_INIT) dummy(0) {
    //cout << name()<<" Skewer constructor" << std::endl;
    SC_THREAD(writeFifos);
    sensitive << clk.pos();
    async_reset_signal_is(reset_bar, false);

    // declare threads for reading from fifos
#define DECL_THREADS(z, i, unused)                                          \
  declare_thread_process(BOOST_PP_CAT(BOOST_PP_CAT(readFifos, i), _handle), \
                         BOOST_PP_STRINGIZE(BOOST_PP_CAT(readFifos, i)),    \
                                            SC_CURRENT_USER_MODULE,         \
                                            BOOST_PP_CAT(readFifos, i));    \
  sensitive << clk.pos();                                                   \
  async_reset_signal_is(reset_bar, false);

    REPEAT(DECL_THREADS)
#undef DECL_THREADS
  }

#undef FIFO_SIZE_INIT

  void writeFifos() {
    din.Reset();
    //cout<<sc_core::sc_time_stamp()<<" "<<name()<<" writeFifos initialization"<<endl;
    wait();

#pragma hls_pipeline_init_interval 1
#pragma hls_pipeline_stall_mode flush
    while (true) {
      Data1D<TTYPE, SIZE,en> input = din.Pop();
      //std::cout <<name()<< " din: " << input << std::endl;

#define FIFO_WRITE(z, i, unused) BOOST_PP_CAT(fifo, i).write(input[i]);
      REPEAT(FIFO_WRITE)
#undef FIFO_WRITE

//#ifndef __SYNTHESIS__
//#define FIFO_PRINT(z, i, unused) std::cout <<name()<<' '<<sc_core::sc_time_stamp()<< " fifo"<<i<<" write "<<input[i]<<" #num_free/#num_available "<<BOOST_PP_CAT(fifo, i).num_free()<<"/"<<BOOST_PP_CAT(fifo, i).num_available()<<endl;
//      REPEAT(FIFO_PRINT)
//#undef FIFO_PRINT
//#endif
    }
  }

#define DECL_FUNCS(z, i, unused)                                \
  void BOOST_PP_CAT(readFifos, i)() {                           \
    dout[i].Reset();                                            \
    wait();                                                     \
    _Pragma("hls_pipeline_init_interval 1")                     \
        _Pragma("hls_pipeline_stall_mode flush") while (true) { \
      dout[i].Push(BOOST_PP_CAT(fifo, i).read());               \
    }                                                           \
  }

  REPEAT(DECL_FUNCS)
      //std::cout <<sc_core::sc_time_stamp()<<BOOST_PP_CAT(fifo,i).name()<<" before read #num_free/#num_available "<<BOOST_PP_CAT(fifo, i).num_free()<<"/"<<BOOST_PP_CAT(fifo, i).num_available()<<endl;\
      //std::cout <<sc_core::sc_time_stamp()<<name()<< " fifo"<<i<<" after read #num_free/#num_available "<<BOOST_PP_CAT(fifo, i).num_free()<<"/"<<BOOST_PP_CAT(fifo, i).num_available()<<endl;
#undef DECL_FUNCS
};

template <typename TTYPE, int SIZE>
class DeserializedSkewer : public sc_module {
 private:
#define DECL_FIFOS(z, i, unused) sc_fifo<TTYPE> BOOST_PP_CAT(fifo, i);
  REPEAT(DECL_FIFOS)
#undef DECL_FIFOS
  int dummy;

 public:
  sc_in<bool> CCS_INIT_S1(clk);
  sc_in<bool> CCS_INIT_S1(reset_bar);

  Connections::In<TTYPE> din[SIZE];
  Connections::Out<Data1D<TTYPE, SIZE> > CCS_INIT_S1(dout);

//#define FIFO_SIZE_INIT(z, i, unused) BOOST_PP_CAT(fifo, i)(DIMENSION - i + 1),
#define FIFO_SIZE_INIT(z, i, unused) BOOST_PP_CAT(fifo, i)(DIMENSION + 1),

  SC_CTOR(DeserializedSkewer) : REPEAT(FIFO_SIZE_INIT) dummy(0) {
    SC_THREAD(readFifos);
    sensitive << clk.pos();
    async_reset_signal_is(reset_bar, false);

    //std::cout<<name()<< fifo0.num_free()<<endl;
    // declare threads for writing to fifos
#define DECL_THREADS(z, i, unused)                                           \
  declare_thread_process(BOOST_PP_CAT(BOOST_PP_CAT(writeFifos, i), _handle), \
                         BOOST_PP_STRINGIZE(BOOST_PP_CAT(writeFifos, i)),    \
                                            SC_CURRENT_USER_MODULE,          \
                                            BOOST_PP_CAT(writeFifos, i));    \
  sensitive << clk.pos();                                                    \
  async_reset_signal_is(reset_bar, false);

    REPEAT(DECL_THREADS)
#undef DECL_THREADS
  }
#undef FIFO_SIZE_INIT

  void readFifos() {
    dout.Reset();
    wait();
    int cnt=0;
      //cout<<name()<<"enter_fifo_read"<<endl;

#pragma hls_pipeline_init_interval 1
#pragma hls_pipeline_stall_mode flush
    while (true) {
      Data1D<TTYPE, SIZE> output;
      //cout<<name()<<" read_fifo_cnt= "<<cnt<<endl;

#ifndef __SYNTHESIS__
//#define FIFO_PRINT(z, i, unused) std::cout <<name()<<' '<<sc_core::sc_time_stamp()<< " fifo"<<i<<" din #num_free/#num_available "<<BOOST_PP_CAT(fifo, i).num_free()<<"/"<<BOOST_PP_CAT(fifo, i).num_available()<<endl;
//      REPEAT(FIFO_PRINT)
//#undef FIFO_PRINT
#endif

#define FIFO_READ(z, i, unused) output[i] = BOOST_PP_CAT(fifo, i).read();
      REPEAT(FIFO_READ)
#undef FIFO_READ
      dout.Push(output);
      cnt++;
    }
  }

#define DECL_FUNCS(z, i, unused)                                \
  void BOOST_PP_CAT(writeFifos, i)() {                          \
    din[i].Reset();                                             \
    wait();                                                     \
    _Pragma("hls_pipeline_init_interval 1")                     \
        _Pragma("hls_pipeline_stall_mode flush") while (true) { \
      BOOST_PP_CAT(fifo, i).write(din[i].Pop());                \
    }                                                           \
  }
  REPEAT(DECL_FUNCS)
//      std::cout <<sc_core::sc_time_stamp()<<BOOST_PP_CAT(fifo,i).name()<<" before read #num_free/#num_available "<<BOOST_PP_CAT(fifo, i).num_free()<<"/"<<BOOST_PP_CAT(fifo, i).num_available()<<endl;\
      std::cout <<sc_core::sc_time_stamp()<<BOOST_PP_CAT(fifo,i).name()<<" after read #num_free/#num_available "<<BOOST_PP_CAT(fifo, i).num_free()<<"/"<<BOOST_PP_CAT(fifo, i).num_available()<<endl;
#undef DECL_FUNCS
};

template <typename TTYPE, int SIZE>
class DeserializedSkewerOut : public sc_module {
 private:
#define DECL_FIFOS(z, i, unused) sc_fifo<TTYPE> BOOST_PP_CAT(fifo, i);
  REPEAT(DECL_FIFOS)
#undef DECL_FIFOS
  int dummy;

 public:
  sc_in<bool> CCS_INIT_S1(clk);
  sc_in<bool> CCS_INIT_S1(reset_bar);

  Connections::In<TTYPE> din[SIZE];
  Connections::Out<Data1D<TTYPE, SIZE> > CCS_INIT_S1(dout);

#define FIFO_SIZE_INIT(z, i, unused) BOOST_PP_CAT(fifo, i)(DIMENSION - i + 1),

  SC_CTOR(DeserializedSkewerOut) : REPEAT(FIFO_SIZE_INIT) dummy(0) {
    SC_THREAD(readFifos);
    sensitive << clk.pos();
    async_reset_signal_is(reset_bar, false);

    // declare threads for writing to fifos
#define DECL_THREADS(z, i, unused)                                           \
  declare_thread_process(BOOST_PP_CAT(BOOST_PP_CAT(writeFifos, i), _handle), \
                         BOOST_PP_STRINGIZE(BOOST_PP_CAT(writeFifos, i)),    \
                                            SC_CURRENT_USER_MODULE,          \
                                            BOOST_PP_CAT(writeFifos, i));    \
  sensitive << clk.pos();                                                    \
  async_reset_signal_is(reset_bar, false);

    REPEAT(DECL_THREADS)
#undef DECL_THREADS
  }
#undef FIFO_SIZE_INIT

  void readFifos() {
    dout.Reset();
    wait();
    int cnt=0;

#pragma hls_pipeline_init_interval 1
#pragma hls_pipeline_stall_mode flush
    while (true) {
      Data1D<TTYPE, SIZE> output;

#define FIFO_READ(z, i, unused) for (int j =0;j<NROWS;j++){ output[i] = BOOST_PP_CAT(fifo, i).read();}
      REPEAT(FIFO_READ)
#undef FIFO_READ

      dout.Push(output);
      cnt++;
      //cout<<name()<<" read_fifo_cnt= "<<cnt<<endl;
    }
  }

#define DECL_FUNCS(z, i, unused)                                \
  void BOOST_PP_CAT(writeFifos, i)() {                          \
    din[i].Reset();                                             \
    wait();                                                     \
    _Pragma("hls_pipeline_init_interval 1")                     \
        _Pragma("hls_pipeline_stall_mode flush") while (true) { \
      BOOST_PP_CAT(fifo, i).write(din[i].Pop());                \
    }                                                           \
  }
  REPEAT(DECL_FUNCS)
#undef DECL_FUNCS
};
#endif  // SKEWER_H_
