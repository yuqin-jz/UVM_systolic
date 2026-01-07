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
#include <vector>          // ⭐ 建议加上
#include <systemc.h>
#define DW_TOP 8
#define N 4
#define NCOLS N
#define NROWS N
typedef short DTYPE;
typedef int PE_DTYPE;
#define POS_DTYPE_OVERFLOW 32767
#define NEG_DTYPE_OVERFLOW -32768
#define DIMENSION NROWS

typedef std::vector<std::vector<DTYPE>> DATA_BLK;
typedef std::vector<std::vector<int>> svDATA_BLK;
template <typename TYPE, size_t SIZE, bool en=1>
  class Data1D {
   public:
    TYPE value[SIZE];
    int len;
    Data1D() {}
 
    TYPE& operator[](unsigned int i) { return this->value[i]; }
    const TYPE& operator[](unsigned int i) const { return this->value[i]; }
 
    //static const unsigned int width = TYPE::width * SIZE;
    static const unsigned int width = (en*sizeof(TYPE)*8 + !en )*SIZE + 32;
 
    template <unsigned int Size>
    void Marshall(Marshaller<Size>& m) {
      m& len;
  #pragma hls_unroll yes
      for (unsigned int i = 0; i < SIZE; i++) {
        m& value[i];
      }
    }
    inline friend void sc_trace(sc_trace_file* tf, const Data1D& Data1D,
                              const std::string& NAME) {
        sc_trace(tf, Data1D.len, NAME + ".len");
        for (unsigned int i = 0; i < SIZE; i++) {
          std::string array_element_name = NAME + ".value[" + std::to_string(i) + "]";
          sc_trace(tf, Data1D.value[i], array_element_name.c_str());
        }
    }
    inline friend std::ostream& operator<<(ostream& os, const Data1D& Data1D) {
      os << "len= "<<Data1D.len << " data: ";
      for (unsigned int i = 0; i < SIZE; i++) {
          os << Data1D.value[i] << " ";
      }
      return os;
    }
  };
 



