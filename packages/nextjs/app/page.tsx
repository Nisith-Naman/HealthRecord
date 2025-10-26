"use client";

import Link from "next/link";
import type { NextPage } from "next";
import { useAccount } from "wagmi";
import { HeartIcon, UserIcon } from "@heroicons/react/24/outline";

// import { Address } from "~~/components/scaffold-eth";

const Home: NextPage = () => {
  const {} = useAccount();

  return (
    <>
      <div className="flex items-center flex-col grow pt-10" style={{ backgroundColor: "black" }}>
        <div className="px-5">
          +
          <h1 className="text-center">
            <span className="block text-2xl mb-2" style={{ fontSize: "50px", color: "blue" }}>
              MedLedger – A Decentralized Health Record System
            </span>
          </h1>
        </div>

        <div className="grow w-full px-8 py-12">
          <div className="flex justify-center items-center gap-12 flex-col md:flex-row">
            {/* Patient Card */}
            <div className="flex flex-col bg-base-100 p-10 text-center items-center max-w-sm rounded-3xl shadow-xl transition transform hover:scale-[1.03] hover:shadow-2xl">
              <UserIcon className="h-12 w-12 fill-secondary" />
              <h2 className="text-2xl font-semibold mt-3 mb-2">Patient Dashboard</h2>
              <p className="text-gray-500 mb-4">
                View your personal health record history and manage consent for doctors and insurers.
              </p>
              <Link href="/patient" passHref className="btn btn-primary btn-wide mt-2">
                Go to Patient Portal
              </Link>
            </div>

            {/* Doctor Card */}
            <div className="flex flex-col bg-base-100 p-10 text-center items-center max-w-sm rounded-3xl shadow-xl transition transform hover:scale-[1.03] hover:shadow-2xl">
              <HeartIcon className="h-12 w-12 fill-secondary" />
              <h2 className="text-2xl font-semibold mt-3 mb-2">Doctor Dashboard</h2>
              <p className="text-gray-500 mb-4">
                Upload new medical files (IPFS) and attach records to a patients token (requires DOCTOR_ROLE)
              </p>
              <Link href="/doctor" passHref className="btn btn-secondary btn-wide mt-2">
                Go to Doctor Portal
              </Link>
            </div>
          </div>

          {/* Default Scaffold-ETH Links - Keep for reference */}
          <div className="text-center mt-12 pt-8 border-t border-base-300">
            <p className="text-sm text-gray-500">
              <Link href="/debug" passHref className="link mr-4">
                Debug Contracts
              </Link>{" "}
              |
              <Link href="/blockexplorer" passHref className="link ml-4">
                Block Explorer
              </Link>
            </p>
          </div>
        </div>
      </div>
    </>
  );
};

export default Home;
