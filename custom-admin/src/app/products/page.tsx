'use client';

import { medusa } from '@/lib/medusa-client';
import { Flex, Heading, Spinner, Table } from '@chakra-ui/react';
import { useRouter } from 'next/navigation';
import { useEffect, useState } from 'react';

interface Product {
  id: string;
  title: string;
  handle: string;
}

export default function ProductsPage() {
  const router = useRouter();
  const [products, setProducts] = useState<Product[]>([]);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    async function fetchProducts() {
      try {
        const { products } = await medusa.admin.product.list();
        setProducts(products as Product[]);
      } finally {
        setLoading(false);
      }
    }

    fetchProducts();
  }, [router]);

  if (loading) {
    return (
      <Flex justify="center" mt={20}>
        <Spinner />
      </Flex>
    );
  }

  return (
    <div>
      <Heading size="md" mb={4}>
        Products
      </Heading>
      <Table.Root>
        <Table.Caption>Products</Table.Caption>
        <Table.Header>
          <Table.Row>
            <Table.ColumnHeader>ID</Table.ColumnHeader>
            <Table.ColumnHeader>Title</Table.ColumnHeader>
            <Table.ColumnHeader>Handle</Table.ColumnHeader>
          </Table.Row>
        </Table.Header>
        <Table.Body>
          {products.map((p) => (
            <Table.Row key={p.id}>
              <Table.Cell>{p.id}</Table.Cell>
              <Table.Cell>{p.title}</Table.Cell>
              <Table.Cell>{p.handle}</Table.Cell>
            </Table.Row>
          ))}
        </Table.Body>
      </Table.Root>
    </div>
  );
}
