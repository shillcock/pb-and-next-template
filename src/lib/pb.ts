import PocketBase from "pocketbase";

const url =
  process.env.NEXT_PUBLIC_POCKETBASE_URL ||
  "https://loan-stream.pockethost.io/";

const client = new PocketBase(url);

export default client;
